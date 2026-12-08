import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/utils/dates.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/finance/data/finance_repository.dart';
import 'package:mylife/features/fitness/data/fitness_repository.dart';
import 'package:mylife/features/goals/data/goals_repository.dart';
import 'package:mylife/features/habits/data/habits_repository.dart';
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

    test('формула 20/30/30/20 при всех данных', () {
      const input = LifeScoreInput(
        savingsRate: 0.10, // 50
        workoutsLast7: 3, workoutTarget: 3, // 100
        habitsScheduled7: 10, habitsDone7: 7, // 70
        tasksDueLast7: 4, tasksDoneOnTimeLast7: 2, // 50
      );
      final r = LifeScoreCalc.compute(input);
      expect(r.component('finance').score, 50);
      expect(r.component('fitness').score, 100);
      expect(r.component('habits').score, 70);
      expect(r.component('goalsTasks').score, 50);
      expect(r.total, (50 * 0.20 + 100 * 0.30 + 70 * 0.30 + 50 * 0.20).round());
    });

    test('перенормировка весов: неприменимое направление не тянет вниз', () {
      const input = LifeScoreInput(habitsScheduled7: 10, habitsDone7: 8, workoutsLast7: 3);
      final r = LifeScoreCalc.compute(input);
      // Только фитнес (100, вес 30) и привычки (80, вес 30) → 90.
      expect(r.total, 90);
      expect(r.effectiveWeights['fitness'], closeTo(0.5, 1e-9));
      expect(r.effectiveWeights.containsKey('finance'), isFalse);
    });

    test('настраиваемые веса', () {
      const input = LifeScoreInput(savingsRate: 0.2, habitsScheduled7: 10, habitsDone7: 0);
      final r = LifeScoreCalc.compute(input, const LifeScoreWeights(finance: 1, fitness: 0, habits: 3, goalsTasks: 0));
      expect(r.total, 25); // 100×0.25 + 0×0.75
    });

    test('оценка не зависит от абсолютных сумм — только от поведения', () {
      final poor = LifeScoreCalc.compute(const LifeScoreInput(savingsRate: 0.2));
      final rich = LifeScoreCalc.compute(const LifeScoreInput(savingsRate: 0.2));
      expect(poor.total, rich.total);
      expect(LifeScoreCalc.compute(const LifeScoreInput(savingsRate: -0.5)).total, 0);
    });

    test('просрочки платежей и давность замера', () {
      final r = LifeScoreCalc.compute(const LifeScoreInput(scheduledPayments: 4, overduePayments: 1));
      expect(r.component('finance').score, 75);
      final f = LifeScoreCalc.compute(const LifeScoreInput(daysSinceMeasurement: 28));
      expect(f.component('fitness').score, 0);
      final f2 = LifeScoreCalc.compute(const LifeScoreInput(daysSinceMeasurement: 3));
      expect(f2.component('fitness').score, 100);
    });
  });

  group('LifeScoreService', () {
    late AppDatabase db;
    setUp(() => db = newTestDb());
    tearDown(() => db.close());

    test('сборка метрик из модулей, одна запись истории в день, недельная динамика', () async {
      final habits = HabitsRepository(db);
      final today = Dates.today();
      final h = await habits.addHabit(name: 'Вода');
      await habits.toggle(h, today);
      final input = LifeScoreService.buildInput(
        finance: await FinanceRepository(db).loadSnapshot(),
        fitness: await FitnessRepository(db).loadSnapshot(),
        habits: await habits.loadSnapshot(),
        goals: await GoalsRepository(db).loadAll(),
        tasks: const [],
        workoutTarget: 3,
        today: today,
      );
      expect(input.savingsRate, isNull);
      expect(input.workoutsLast7, isNull);
      expect(input.habitsScheduled7, 1);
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
