import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';

class HabitStats {
  const HabitStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.completedLast30,
    required this.scheduledLast30,
    required this.totalCompletions,
  });
  final int currentStreak;
  final int bestStreak;
  final int completedLast30;
  final int scheduledLast30;
  final int totalCompletions;

  double? get rate30 =>
      scheduledLast30 == 0 ? null : completedLast30 / scheduledLast30;
}

class HabitCalc {
  HabitCalc._();

  static const allDays = 127;

  /// Пн = бит 0 ... Вс = бит 6.
  static int bit(int weekday) => 1 << (weekday - 1);

  static bool isScheduled(Habit h, DateTime day) {
    if (h.scheduleType == 'daily') return true;
    return (h.weekdays & bit(day.weekday)) != 0;
  }

  static String scheduleLabel(Habit h) {
    if (h.scheduleType == 'daily' || h.weekdays == allDays) return 'Каждый день';
    final days = [
      for (var i = 1; i <= 7; i++)
        if ((h.weekdays & bit(i)) != 0) Dates.weekdaysShort[i - 1]
    ];
    return days.join(', ');
  }

  /// Серия: подряд идущие запланированные дни с отметкой.
  /// Незапланированные дни серию не прерывают. Сегодняшний день без
  /// отметки серию не обнуляет (день ещё не закончился).
  static int currentStreak(Habit h, Set<int> doneKeys, DateTime today) {
    var streak = 0;
    var d = Dates.day(today);
    final created = Dates.day(h.createdAt);
    for (var i = 0; i < 3660; i++) {
      if (d.isBefore(created) && !doneKeys.contains(Dates.key(d))) break;
      if (isScheduled(h, d)) {
        final done = doneKeys.contains(Dates.key(d));
        if (done) {
          streak++;
        } else if (i != 0) {
          break;
        }
      }
      d = d.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int bestStreak(Habit h, Set<int> doneKeys) {
    if (doneKeys.isEmpty) return 0;
    final sorted = doneKeys.toList()..sort();
    var best = 0;
    var cur = 0;
    var d = Dates.fromKey(sorted.first);
    final end = Dates.fromKey(sorted.last);
    while (!d.isAfter(end)) {
      if (isScheduled(h, d)) {
        if (doneKeys.contains(Dates.key(d))) {
          cur++;
          if (cur > best) best = cur;
        } else {
          cur = 0;
        }
      }
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return best;
  }

  /// Выполнение за период [from, to] включительно (только запланированные дни,
  /// начиная с даты создания привычки).
  static (int done, int scheduled) completion(
      Habit h, Set<int> doneKeys, DateTime from, DateTime to) {
    var done = 0;
    var scheduled = 0;
    var d = Dates.day(from);
    final created = Dates.day(h.createdAt);
    final end = Dates.day(to);
    while (!d.isAfter(end)) {
      if (!d.isBefore(created) && isScheduled(h, d)) {
        scheduled++;
        if (doneKeys.contains(Dates.key(d))) done++;
      }
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return (done, scheduled);
  }

  static HabitStats stats(Habit h, Set<int> doneKeys, DateTime today) {
    final (done, scheduled) = completion(
        h, doneKeys, today.subtract(const Duration(days: 29)), today);
    return HabitStats(
      currentStreak: currentStreak(h, doneKeys, today),
      bestStreak: bestStreak(h, doneKeys),
      completedLast30: done,
      scheduledLast30: scheduled,
      totalCompletions: doneKeys.length,
    );
  }
}
