import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../../fitness/data/fitness_repository.dart';
import '../../fitness/domain/fitness_calc.dart';

enum CalendarEventType {
  workout,
  measurement,
  task,
}

extension CalendarEventTypeLabel on CalendarEventType {
  String get label => switch (this) {
        CalendarEventType.workout => 'Тренировки',
        CalendarEventType.measurement => 'Измерения',
        CalendarEventType.task => 'Задачи',
      };
}

class CalendarEvent {
  const CalendarEvent({
    required this.date,
    required this.type,
    required this.title,
    this.subtitle,
    this.done = false,
    this.route,
    required this.uid,
  });
  final DateTime date;
  final CalendarEventType type;
  final String title;
  final String? subtitle;

  /// Событие выполнено.
  final bool done;

  final String? route;

  /// Уникальный ключ — гарантия отсутствия дубликатов.
  final String uid;
}

/// Календарь не хранит события — он собирает их из модулей при каждом
/// построении, поэтому дубликатов «копий» данных не бывает.
class CalendarBuilder {
  CalendarBuilder._();

  static List<CalendarEvent> build({
    required DateTime from,
    required DateTime to, // не включительно
    FitnessSnapshot? fitness,
    List<Task> tasks = const [],
  }) {
    final out = <String, CalendarEvent>{};
    bool inRange(DateTime d) => !d.isBefore(from) && d.isBefore(to);
    void add(CalendarEvent e) {
      if (inRange(e.date)) out.putIfAbsent(e.uid, () => e);
    }

    // ---- Тренировки и замеры ----
    if (fitness != null) {
      for (final s in fitness.sessions) {
        add(CalendarEvent(
          date: Dates.day(s.startedAt),
          type: CalendarEventType.workout,
          title: s.title,
          subtitle: s.finishedAt == null
              ? 'Идёт сейчас'
              : (s.durationSec != null
                  ? Dates.duration(Duration(seconds: s.durationSec!))
                  : null),
          done: s.finishedAt != null,
          route: '/fitness/workout/${s.id}',
          uid: 'workout:${s.id}',
        ));
      }
      for (final m in fitness.measurements) {
        add(CalendarEvent(
          date: Dates.day(m.date),
          type: CalendarEventType.measurement,
          title: 'Измерения тела',
          subtitle: m.weight != null ? Units.kg(m.weight!) : null,
          done: true,
          route: '/fitness/measurements',
          uid: 'measure:${m.id}',
        ));
      }
    }

    // ---- Задачи ----
    for (final task in tasks) {
      if (task.dueDate == null) continue;
      add(CalendarEvent(
        date: Dates.day(task.dueDate!),
        type: CalendarEventType.task,
        title: task.title,
        subtitle: task.status == 'done' ? 'Выполнена' : null,
        done: task.status == 'done',
        route: '/more/tasks',
        uid: 'task:${task.id}',
      ));
    }

    final list = out.values.toList()
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.type.index.compareTo(b.type.index);
      });
    return list;
  }
}
