import 'package:drift/drift.dart';

import '../../../data/database/app_database.dart';
import '../../../core/errors/domain_exception.dart';

class GoalView {
  GoalView(this.goal, this.progress, this.milestones);
  final Goal goal;

  /// История прогресса, от старых к новым.
  final List<GoalProgressEntry> progress;
  final List<GoalMilestone> milestones;
}

class GoalsRepository {
  GoalsRepository(this.db);
  final AppDatabase db;

  List<TableInfo<Table, dynamic>> get watchedTables =>
      [db.goals, db.goalProgress, db.goalMilestones];

  Future<List<GoalView>> loadAll() async {
    final goals = await (db.select(db.goals)
          ..orderBy([(t) => OrderingTerm.asc(t.status), (t) => OrderingTerm.asc(t.deadline)]))
        .get();
    final prog = await (db.select(db.goalProgress)
          ..orderBy([(t) => OrderingTerm.asc(t.date), (t) => OrderingTerm.asc(t.id)]))
        .get();
    final ms = await (db.select(db.goalMilestones)
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex), (t) => OrderingTerm.asc(t.id)]))
        .get();
    return [
      for (final g in goals)
        GoalView(g, prog.where((p) => p.goalId == g.id).toList(),
            ms.where((m) => m.goalId == g.id).toList()),
    ];
  }

  Future<int> addGoal(GoalsCompanion g) {
    if (!g.title.present || g.title.value.trim().isEmpty) {
      throw DomainException('Укажите название цели');
    }
    if (g.deadline.present &&
        g.deadline.value != null &&
        g.deadline.value!.isBefore(g.startDate.value)) {
      throw DomainException('Дедлайн раньше даты начала');
    }
    return db.transaction(() async {
      final id = await db.into(db.goals).insert(g);
      await db.into(db.goalProgress).insert(GoalProgressCompanion.insert(
          goalId: id,
          date: g.startDate.value,
          value: g.currentValue.present ? g.currentValue.value : 0,
          note: const Value('Старт')));
      return id;
    });
  }

  Future<void> updateGoal(Goal g) {
    if (g.title.trim().isEmpty) throw DomainException('Укажите название цели');
    return db.update(db.goals).replace(g);
  }

  Future<void> deleteGoal(int id) =>
      (db.delete(db.goals)..where((t) => t.id.equals(id))).go();

  /// Новое текущее значение + запись в историю прогресса.
  /// При достижении цели статус становится «done».
  Future<void> logProgress(Goal g, double value, {String? note, DateTime? date}) async {
    await db.transaction(() async {
      await db.into(db.goalProgress).insert(GoalProgressCompanion.insert(
          goalId: g.id,
          date: date ?? DateTime.now(),
          value: value,
          note: Value(note == null || note.trim().isEmpty ? null : note.trim())));
      final increasing = g.targetValue >= g.startValue;
      final reached = increasing ? value >= g.targetValue : value <= g.targetValue;
      await (db.update(db.goals)..where((t) => t.id.equals(g.id))).write(
          GoalsCompanion(
              currentValue: Value(value),
              status: Value(reached ? 'done' : (g.status == 'done' ? 'active' : g.status))));
    });
  }

  Future<void> deleteProgress(int id) =>
      (db.delete(db.goalProgress)..where((t) => t.id.equals(id))).go();

  Future<void> setStatus(int id, String status) =>
      (db.update(db.goals)..where((t) => t.id.equals(id)))
          .write(GoalsCompanion(status: Value(status)));

  Future<int> addMilestone(int goalId, String title, {DateTime? due}) async {
    if (title.trim().isEmpty) throw DomainException('Укажите этап');
    final count = await (db.select(db.goalMilestones)
          ..where((t) => t.goalId.equals(goalId)))
        .get();
    return db.into(db.goalMilestones).insert(GoalMilestonesCompanion.insert(
        goalId: goalId,
        title: title.trim(),
        dueDate: Value(due),
        orderIndex: Value(count.length)));
  }

  Future<void> toggleMilestone(GoalMilestone m) =>
      (db.update(db.goalMilestones)..where((t) => t.id.equals(m.id)))
          .write(GoalMilestonesCompanion(done: Value(!m.done)));

  Future<void> deleteMilestone(int id) =>
      (db.delete(db.goalMilestones)..where((t) => t.id.equals(id))).go();
}
