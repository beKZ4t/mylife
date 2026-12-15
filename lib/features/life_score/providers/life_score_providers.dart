import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/db_provider.dart';
import '../../fitness/providers/fitness_providers.dart';
import '../../goals/providers/goals_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../../tasks/providers/tasks_providers.dart';
import '../data/life_score_service.dart';
import '../domain/life_score_calc.dart';

final lifeScoreServiceProvider =
    Provider((ref) => LifeScoreService(ref.watch(databaseProvider)));

/// Автоматический пересчёт: зависит от снимков всех модулей и настроек.
/// Пока какой-то модуль загружается — null (а не 0).
final lifeScoreProvider = Provider<LifeScoreResult?>((ref) {
  final fitness = ref.watch(fitnessSnapshotProvider).value;
  final goals = ref.watch(goalsProvider).value;
  final tasks = ref.watch(tasksProvider).value;
  final prefs = ref.watch(prefsValueProvider);
  if (fitness == null || goals == null || tasks == null) {
    return null;
  }
  final today = Dates.today();
  final input = LifeScoreService.buildInput(
    fitness: fitness,
    goals: goals,
    tasks: tasks,
    workoutTarget: prefs.workoutTarget,
    today: today,
  );
  final result = LifeScoreCalc.compute(input, prefs.lifeScoreWeights);
  // История пишется асинхронно; повторная запись того же значения пропускается.
  Future.microtask(() => ref.read(lifeScoreServiceProvider).saveToday(result));
  return result;
});

final lifeScoreHistoryProvider = StreamProvider<List<LifeScoreEntry>>(
    (ref) => ref.watch(lifeScoreServiceProvider).watchHistory());

final lifeScoreWeeklyChangeProvider = Provider<int?>((ref) {
  final r = ref.watch(lifeScoreProvider);
  final h = ref.watch(lifeScoreHistoryProvider).value ?? const [];
  return LifeScoreService.weeklyChange(h, r?.total, Dates.today());
});
