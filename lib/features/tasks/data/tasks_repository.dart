import 'package:drift/drift.dart';

import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../../../core/errors/domain_exception.dart';

class TasksRepository {
  TasksRepository(this.db);
  final AppDatabase db;

  Stream<List<Task>> watchAll() => (db.select(db.tasks)
        ..orderBy([(t) => OrderingTerm.asc(t.dueDate), (t) => OrderingTerm.desc(t.priority)]))
      .watch();

  Future<List<Task>> all() => db.select(db.tasks).get();

  Future<int> addTask({
    required String title,
    String? notes,
    DateTime? dueDate,
    int priority = 0,
    String? category,
    DateTime? reminderAt,
    int? goalId,
  }) {
    if (title.trim().isEmpty) throw DomainException('Укажите название задачи');
    return db.into(db.tasks).insert(TasksCompanion.insert(
          title: title.trim(),
          notes: Value(_c(notes)),
          dueDate: Value(dueDate),
          priority: Value(priority.clamp(0, 3)),
          category: Value(_c(category)),
          reminderAt: Value(reminderAt),
          goalId: Value(goalId),
          createdAt: DateTime.now(),
        ));
  }

  Future<void> updateTask(Task t) {
    if (t.title.trim().isEmpty) throw DomainException('Укажите название задачи');
    return db.update(db.tasks).replace(t);
  }

  Future<void> deleteTask(int id) =>
      (db.delete(db.tasks)..where((t) => t.id.equals(id))).go();

  Future<void> setDone(Task t, bool done) =>
      (db.update(db.tasks)..where((x) => x.id.equals(t.id))).write(TasksCompanion(
          status: Value(done ? 'done' : 'todo'),
          completedAt: Value(done ? DateTime.now() : null)));

  Future<List<String>> categories() async {
    final rows = await db.select(db.tasks).get();
    return rows.map((t) => t.category).whereType<String>().toSet().toList()..sort();
  }

  static String? _c(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  /// Удобная проверка для Life Score.
  static bool doneOnTime(Task t) =>
      t.status == 'done' &&
      t.completedAt != null &&
      (t.dueDate == null || !Dates.day(t.completedAt!).isAfter(Dates.day(t.dueDate!)));
}
