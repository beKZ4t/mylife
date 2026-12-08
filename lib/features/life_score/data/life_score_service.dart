import 'package:drift/drift.dart';

import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/credit_calc.dart';
import '../../fitness/data/fitness_repository.dart';
import '../../goals/data/goals_repository.dart';
import '../../goals/domain/goal_calc.dart';
import '../../habits/data/habits_repository.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../tasks/domain/task_calc.dart';
import '../domain/life_score_calc.dart';

/// Собирает метрики из всех модулей, считает Life Score и ведёт историю.
class LifeScoreService {
  LifeScoreService(this.db);
  final AppDatabase db;

  /// Чистая функция: метрики из снимков модулей. Ничего не пишет в базу.
  static LifeScoreInput buildInput({
    required FinanceSnapshot finance,
    required FitnessSnapshot fitness,
    required HabitsSnapshot habits,
    required List<GoalView> goals,
    required List<Task> tasks,
    required int workoutTarget,
    required DateTime today,
  }) {
    // ---- Finance ----
    final month = finance.cashFlow(Dates.monthStart(today), Dates.nextMonthStart(today));
    final ym = today.year * 100 + today.month;
    final monthBudgets = <int, int>{};
    for (final b in finance.budgets) {
      if (b.month == 0) monthBudgets.putIfAbsent(b.categoryId, () => b.limitAmount);
    }
    for (final b in finance.budgets) {
      if (b.month == ym) monthBudgets[b.categoryId] = b.limitAmount;
    }
    final spent = <int, int>{};
    for (final t in finance.transactions) {
      if (t.type != 'expense' ||
          t.date.isBefore(Dates.monthStart(today)) ||
          !t.date.isBefore(Dates.nextMonthStart(today))) {
        continue;
      }
      spent[t.categoryId] = (spent[t.categoryId] ?? 0) + t.amount;
    }
    final kept = monthBudgets.entries.where((e) => (spent[e.key] ?? 0) <= e.value).length;

    var scheduled = 0;
    var overdue = 0;
    for (final l in finance.loans) {
      if (l.loan.closed || l.summary.remaining <= 0) continue;
      scheduled++;
      if (l.overdue) overdue++;
    }
    for (final i in finance.installments) {
      if (i.summary.isClosed) continue;
      scheduled++;
      if (i.summary.isOverdue) overdue++;
    }
    for (final d in finance.debts) {
      if (d.debt.direction != 'i_owe' || d.debt.dueDate == null) continue;
      if (d.summary.remaining <= 0) continue;
      scheduled++;
      if (d.summary.status == DebtStatus.overdue) overdue++;
    }

    // ---- Fitness ----
    final hasWorkouts = fitness.finished.isNotEmpty;
    final workouts7 = hasWorkouts
        ? fitness.finished
            .where((s) => !s.startedAt.isBefore(today.subtract(const Duration(days: 6))))
            .length
        : null;
    final lastMeasure =
        fitness.measurements.isEmpty ? null : fitness.measurements.first.date;

    // ---- Habits ----
    final (hDone, hSched) = habits.last7(today);

    // ---- Tasks ----
    final weekAgo = today.subtract(const Duration(days: 6));
    var due7 = 0;
    var onTime7 = 0;
    var overdueNow = 0;
    for (final t in tasks) {
      if (TaskCalc.isOverdue(t, today)) overdueNow++;
      if (t.dueDate == null) continue;
      final d = Dates.day(t.dueDate!);
      if (d.isBefore(weekAgo) || d.isAfter(today)) continue;
      if (t.status == 'done') {
        due7++;
        if (TasksRepository.doneOnTime(t)) onTime7++;
      }
    }

    final track = <double>[];
    for (final g in goals) {
      if (g.goal.status != 'active') continue;
      final r = GoalCalc.onTrackRatio(g.goal, today);
      if (r != null) track.add(r);
    }

    return LifeScoreInput(
      savingsRate: month.savingsRate,
      budgetsTotal: monthBudgets.length,
      budgetsKept: kept,
      scheduledPayments: scheduled,
      overduePayments: overdue,
      workoutsLast7: workouts7,
      workoutTarget: workoutTarget,
      daysSinceMeasurement:
          lastMeasure == null ? null : Dates.daysBetween(lastMeasure, today),
      habitsScheduled7: hSched,
      habitsDone7: hDone,
      tasksDueLast7: due7,
      tasksDoneOnTimeLast7: onTime7,
      tasksOverdueNow: overdueNow,
      goalsOnTrack: track,
    );
  }

  Stream<List<LifeScoreEntry>> watchHistory() => (db.select(db.lifeScoreHistory)
        ..orderBy([(t) => OrderingTerm.asc(t.dayKey)]))
      .watch();

  /// Одна запись в день; перезаписывается при пересчёте.
  /// Если данных нет (total == null) — история не пишется (никаких «нулей»).
  Future<void> saveToday(LifeScoreResult r, {DateTime? today}) async {
    if (r.total == null) return;
    final d = today ?? Dates.today();
    final key = Dates.key(d);
    final existing = await (db.select(db.lifeScoreHistory)
          ..where((t) => t.dayKey.equals(key)))
        .getSingleOrNull();
    int? c(String k) => r.component(k).score;
    if (existing != null &&
        existing.total == r.total &&
        existing.finance == c('finance') &&
        existing.fitness == c('fitness') &&
        existing.habits == c('habits') &&
        existing.goalsTasks == c('goalsTasks')) {
      return;
    }
    await db.into(db.lifeScoreHistory).insertOnConflictUpdate(
          LifeScoreHistoryCompanion.insert(
            id: existing == null ? const Value.absent() : Value(existing.id),
            dayKey: key,
            total: r.total!,
            finance: Value(c('finance')),
            fitness: Value(c('fitness')),
            habits: Value(c('habits')),
            goalsTasks: Value(c('goalsTasks')),
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// Изменение за неделю: сегодня минус ближайшая запись ≥ 7 дней назад.
  static int? weeklyChange(List<LifeScoreEntry> history, int? current, DateTime today) {
    if (current == null || history.isEmpty) return null;
    final cutoff = Dates.key(today.subtract(const Duration(days: 7)));
    LifeScoreEntry? ref;
    for (final e in history) {
      if (e.dayKey <= cutoff) ref = e;
    }
    return ref == null ? null : current - ref.total;
  }
}
