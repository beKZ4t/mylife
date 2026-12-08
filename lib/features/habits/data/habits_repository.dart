import 'package:drift/drift.dart';

import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../../../core/errors/domain_exception.dart';
import '../domain/habit_calc.dart';

class HabitView {
  HabitView(this.habit, this.doneKeys, this.stats);
  final Habit habit;
  final Set<int> doneKeys;
  final HabitStats stats;

  bool doneOn(DateTime d) => doneKeys.contains(Dates.key(d));
  bool scheduledOn(DateTime d) => HabitCalc.isScheduled(habit, d);
}

class HabitsSnapshot {
  HabitsSnapshot(this.habits);
  final List<HabitView> habits;

  List<HabitView> get active => habits.where((h) => !h.habit.archived).toList();

  List<HabitView> scheduledOn(DateTime d) =>
      active.where((h) => h.scheduledOn(d)).toList();

  (int done, int total) todayProgress(DateTime today) {
    final list = scheduledOn(today);
    return (list.where((h) => h.doneOn(today)).length, list.length);
  }

  /// Выполнение за последние 7 дней (включая сегодня).
  (int done, int scheduled) last7(DateTime today) {
    var done = 0;
    var scheduled = 0;
    for (final h in active) {
      final r = HabitCalc.completion(h.habit, h.doneKeys,
          today.subtract(const Duration(days: 6)), today);
      done += r.$1;
      scheduled += r.$2;
    }
    return (done, scheduled);
  }

  int get bestCurrentStreak =>
      active.fold(0, (a, h) => h.stats.currentStreak > a ? h.stats.currentStreak : a);
}

class HabitsRepository {
  HabitsRepository(this.db);
  final AppDatabase db;

  List<TableInfo<Table, dynamic>> get watchedTables =>
      [db.habits, db.habitCompletions];

  Future<HabitsSnapshot> loadSnapshot({DateTime? today}) async {
    final t = today ?? Dates.today();
    final habits = await (db.select(db.habits)
          ..orderBy([(h) => OrderingTerm.asc(h.sortOrder), (h) => OrderingTerm.asc(h.id)]))
        .get();
    final comps = await db.select(db.habitCompletions).get();
    final byHabit = <int, Set<int>>{};
    for (final c in comps) {
      byHabit.putIfAbsent(c.habitId, () => {}).add(c.dayKey);
    }
    return HabitsSnapshot([
      for (final h in habits)
        HabitView(h, byHabit[h.id] ?? {},
            HabitCalc.stats(h, byHabit[h.id] ?? {}, t)),
    ]);
  }

  Future<int> addHabit({
    required String name,
    String icon = 'check',
    String scheduleType = 'daily',
    int weekdays = HabitCalc.allDays,
    int? reminderMinutes,
  }) {
    if (name.trim().isEmpty) throw DomainException('Укажите название');
    if (scheduleType == 'weekly' && weekdays == 0) {
      throw DomainException('Выберите хотя бы один день');
    }
    return db.into(db.habits).insert(HabitsCompanion.insert(
          name: name.trim(),
          icon: Value(icon),
          scheduleType: Value(scheduleType),
          weekdays: Value(scheduleType == 'daily' ? HabitCalc.allDays : weekdays),
          reminderMinutes: Value(reminderMinutes),
          createdAt: Dates.today(),
        ));
  }

  Future<void> updateHabit(Habit h) {
    if (h.name.trim().isEmpty) throw DomainException('Укажите название');
    if (h.scheduleType == 'weekly' && h.weekdays == 0) {
      throw DomainException('Выберите хотя бы один день');
    }
    return db.update(db.habits).replace(h);
  }

  Future<void> deleteHabit(int id) =>
      (db.delete(db.habits)..where((t) => t.id.equals(id))).go();

  Future<void> setArchived(int id, bool archived) =>
      (db.update(db.habits)..where((t) => t.id.equals(id)))
          .write(HabitsCompanion(archived: Value(archived)));

  /// Переключает отметку выполнения за день. Будущие дни отмечать нельзя.
  Future<bool> toggle(int habitId, DateTime day) async {
    final d = Dates.day(day);
    if (d.isAfter(Dates.today())) {
      throw DomainException('Нельзя отметить будущий день');
    }
    final key = Dates.key(d);
    final existing = await (db.select(db.habitCompletions)
          ..where((t) => t.habitId.equals(habitId) & t.dayKey.equals(key)))
        .getSingleOrNull();
    if (existing != null) {
      await (db.delete(db.habitCompletions)..where((t) => t.id.equals(existing.id)))
          .go();
      return false;
    }
    await db.into(db.habitCompletions).insert(HabitCompletionsCompanion.insert(
        habitId: habitId, dayKey: key, completedAt: DateTime.now()));
    return true;
  }
}
