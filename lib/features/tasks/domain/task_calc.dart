import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';

enum TaskFilter { today, tomorrow, week, overdue, done, all }

extension TaskFilterLabel on TaskFilter {
  String get label => switch (this) {
        TaskFilter.today => 'Сегодня',
        TaskFilter.tomorrow => 'Завтра',
        TaskFilter.week => 'Неделя',
        TaskFilter.overdue => 'Просроченные',
        TaskFilter.done => 'Выполненные',
        TaskFilter.all => 'Все',
      };
}

class TaskCalc {
  TaskCalc._();

  static const priorities = ['Без приоритета', 'Низкий', 'Средний', 'Высокий'];

  static bool isDone(Task t) => t.status == 'done';

  static bool isOverdue(Task t, DateTime today) =>
      !isDone(t) && t.dueDate != null && Dates.day(t.dueDate!).isBefore(today);

  static bool matches(Task t, TaskFilter f, DateTime today) {
    final due = t.dueDate == null ? null : Dates.day(t.dueDate!);
    switch (f) {
      case TaskFilter.today:
        return !isDone(t) && due != null && Dates.sameDay(due, today);
      case TaskFilter.tomorrow:
        return !isDone(t) &&
            due != null &&
            Dates.sameDay(due, today.add(const Duration(days: 1)));
      case TaskFilter.week:
        return !isDone(t) &&
            due != null &&
            !due.isBefore(today) &&
            due.isBefore(today.add(const Duration(days: 7)));
      case TaskFilter.overdue:
        return isOverdue(t, today);
      case TaskFilter.done:
        return isDone(t);
      case TaskFilter.all:
        return true;
    }
  }

  static List<Task> filter(Iterable<Task> tasks, TaskFilter f, DateTime today) {
    final list = tasks.where((t) => matches(t, f, today)).toList();
    list.sort((a, b) {
      final p = b.priority.compareTo(a.priority);
      if (p != 0 && f != TaskFilter.done) return p;
      final ad = a.dueDate ?? DateTime(9999);
      final bd = b.dueDate ?? DateTime(9999);
      return ad.compareTo(bd);
    });
    return list;
  }
}
