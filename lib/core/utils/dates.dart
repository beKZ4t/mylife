import 'package:intl/intl.dart';

/// Работа с датами без часовых сюрпризов: «день» — это локальная дата 00:00.
class Dates {
  Dates._();

  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime today() => day(DateTime.now());
  static DateTime monthStart(DateTime d) => DateTime(d.year, d.month);
  static DateTime nextMonthStart(DateTime d) => DateTime(d.year, d.month + 1);
  static DateTime weekStart(DateTime d) =>
      day(d).subtract(Duration(days: d.weekday - 1));

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Ключ дня yyyymmdd — для уникальных отметок (привычки, история).
  static int key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
  static DateTime fromKey(int k) =>
      DateTime(k ~/ 10000, (k ~/ 100) % 100, k % 100);

  /// Добавляет месяцы с сохранением дня (31 янв + 1 мес = 28/29 фев).
  static DateTime addMonths(DateTime d, int months) {
    final y = d.year + ((d.month - 1 + months) ~/ 12);
    final m = ((d.month - 1 + months) % 12) + 1;
    final lastDay = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, d.day > lastDay ? lastDay : d.day, d.hour, d.minute);
  }

  static int daysBetween(DateTime a, DateTime b) =>
      day(b).difference(day(a)).inDays;

  static final _dMMM = DateFormat('d MMM', 'ru');
  static final _dMMMMy = DateFormat('d MMMM y', 'ru');
  static final _dMMy = DateFormat('dd.MM.yyyy', 'ru');
  static final _monthYear = DateFormat('LLLL y', 'ru');
  static final _hm = DateFormat('HH:mm', 'ru');
  static final _eeee = DateFormat('EEEE, d MMMM', 'ru');

  static String short(DateTime d) => _dMMM.format(d);
  static String long(DateTime d) => _dMMMMy.format(d);
  static String numeric(DateTime d) => _dMMy.format(d);
  static String month(DateTime d) => _capitalize(_monthYear.format(d));
  static String time(DateTime d) => _hm.format(d);
  static String weekdayLong(DateTime d) => _capitalize(_eeee.format(d));

  static const weekdaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  static String relative(DateTime d) {
    final diff = daysBetween(today(), d);
    if (diff == 0) return 'Сегодня';
    if (diff == 1) return 'Завтра';
    if (diff == -1) return 'Вчера';
    return short(d);
  }

  static String duration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return '$h ч ${m.toString().padLeft(2, '0')} мин';
    return '$m мин';
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
