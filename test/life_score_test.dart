import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/utils/dates.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/fitness/data/fitness_repository.dart';
import 'package:mylife/features/goals/data/goals_repository.dart';
import 'package:mylife/features/life_score/data/life_score_service.dart';
import 'package:mylife/features/life_score/domain/life_score_calc.dart';

import 'helpers.dart';

void main() {
  group('LifeScoreCalc', () {
    test('нет данных — null, а не 0', () {
      final r = LifeScoreCalc.compute(const LifeScoreInput());
      expect(r.total, isNull);
      expect(r.components.every((c) => c.score == null), isTrue);
    });

    test('формула 60/40 при всех данных', () {
      final r = LifeScoreCalc.compute(const LifeScoreInput(
        workoutsLast7: 3, workoutTarget: 3, // 100
        tasksDueLast7: 4, tasksDoneOnTimeLast7: 2, // 50
      ));
      expect(r.components.map((c) => c.key), ['fitness', 'goalsTasks']);
      expect(r.total, 80);
    });

    test('перенормировка весов: неприменимое направление не тянет вниз', () {
      final r = LifeScoreCalc.compute(const LifeScoreInput(workoutsLast7: 3));
      expect(r.total, 100);
      expect(r.effectiveWeights, {'fitness': 1.0});
    });

    test('сохранённые веса с удалёнными направлениями', () {
      final old = LifeScoreWeights.fromMap({'finance': 20, 'fitness': 30, 'habits': 30, 'goalsTasks': 20});
      const input = LifeScoreInput(workoutsLast7: 3, tasksDueLast7: 4, tasksDoneOnTimeLast7: 2);
      expect(LifeScoreCalc.compute(input, old).total, 80); // 30:20 = 60:40
      // Весь вес был на удалённых направлениях — берутся значения по умолчанию.
      final gone = LifeScoreWeights.fromMap({'finance': 50, 'fitness': 0, 'habits': 50, 'goalsTasks': 0});
      expect(gone.fitness, LifeScoreWeights.defaults.fitness);
    });

    test('давность замера', () {
      int? f(int d) => LifeScoreCalc.compute(LifeScoreInput(daysSinceMeasurement: d)).component('fitness').score;
      expect(f(28), 0);
      expect(f(3), 100);
    });
  });

  group('LifeScoreService', () {
    late AppDatabase db;
    setUp(() => db = newTestDb());
    tearDown(() => db.close());

    test('сборка метрик из модулей, одна запись истории в день, недельная динамика', () async {
      final today = Dates.today();
      final fitness = FitnessRepository(db);
      await fitness.saveField('weight', 82500, today);
      final input = LifeScoreService.buildInput(
        fitness: await fitness.loadSnapshot(),
        goals: await GoalsRepository(db).loadAll(),
        tasks: const [],
        workoutTarget: 3,
        today: today,
      );
      expect(input.workoutsLast7, isNull);
      expect(input.daysSinceMeasurement, 0);
      final r = LifeScoreCalc.compute(input);
      expect(r.total, 100);

      final service = LifeScoreService(db);
      await service.saveToday(r, today: today);
      await service.saveToday(r, today: today);
      await service.saveToday(LifeScoreCalc.compute(const LifeScoreInput()), today: today); // null не пишется
      final history = await db.select(db.lifeScoreHistory).get();
      expect(history, hasLength(1));

      final old = LifeScoreEntry(
          id: 99, dayKey: Dates.key(today.subtract(const Duration(days: 7))), total: 60,
          finance: null, fitness: null, habits: 60, goalsTasks: null, updatedAt: today);
      expect(LifeScoreService.weeklyChange([old, ...history], 100, today), 40);
      expect(LifeScoreService.weeklyChange(history, 100, today), isNull);
    });
  });
}
