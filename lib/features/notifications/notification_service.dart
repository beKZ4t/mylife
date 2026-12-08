import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/utils/dates.dart';
import '../finance/data/finance_repository.dart';
import '../habits/data/habits_repository.dart';
import '../settings/data/settings_repository.dart';
import '../../data/database/app_database.dart';

/// Ключи переключателей уведомлений в настройках.
class NotifKeys {
  NotifKeys._();
  static const workouts = 'workouts';
  static const measurements = 'measurements';
  static const habits = 'habits';
  static const loans = 'loans';
  static const installments = 'installments';
  static const tasks = 'tasks';
  static const goals = 'goals';

  static const labels = {
    workouts: 'Тренировки',
    measurements: 'Еженедельные измерения',
    habits: 'Привычки',
    loans: 'Платежи по кредитам',
    installments: 'Платежи по рассрочкам',
    tasks: 'Задачи',
    goals: 'Дедлайны целей',
  };
}

/// Локальные уведомления. Разрешение запрашивается только в момент,
/// когда пользователь включает соответствующую функцию.
/// Планирование идемпотентно: всё отменяется и создаётся заново.
class NotificationService {
  NotificationService();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// iOS позволяет хранить не более 64 запланированных уведомлений.
  static const _iosLimit = 60;

  bool get _supported => !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  Future<void> init() async {
    if (_initialized || !_supported) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Almaty'));
    }
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
        settings: const InitializationSettings(iOS: darwin, macOS: darwin));
    _initialized = true;
  }

  /// Запрос разрешения (вызывается при включении переключателя).
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    await init();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final granted =
        await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return granted ?? false;
  }

  static const _details = NotificationDetails(
    iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
  );

  Future<void> _at(int id, DateTime when, String title, String body,
      {DateTimeComponents? repeat}) async {
    final tzWhen = tz.TZDateTime.from(when, tz.local);
    if (repeat == null && tzWhen.isBefore(tz.TZDateTime.now(tz.local))) return;
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tzWhen,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: title,
      body: body,
      matchDateTimeComponents: repeat,
    );
  }

  /// Следующая дата с указанным днём недели и временем.
  static DateTime nextWeekday(int weekday, int minutes, DateTime now) {
    var d = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    while (d.weekday != weekday || !d.isAfter(now)) {
      d = DateTime(d.year, d.month, d.day + 1, d.hour, d.minute);
    }
    return d;
  }

  static DateTime nextDaily(int minutes, DateTime now) {
    final d = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    return d.isAfter(now) ? d : d.add(const Duration(days: 1));
  }

  /// Перепланирует все уведомления по текущим данным и настройкам.
  Future<void> rescheduleAll({
    required AppPrefs prefs,
    required FinanceSnapshot? finance,
    required HabitsSnapshot? habits,
    required List<Task> tasks,
    required List<Goal> goals,
  }) async {
    if (!_supported) return;
    await init();
    await _plugin.cancelAll();
    final now = DateTime.now();
    var id = 1;
    var budget = _iosLimit;
    Future<void> schedule(DateTime when, String title, String body,
        {DateTimeComponents? repeat}) async {
      if (budget <= 0) return;
      budget--;
      await _at(id++, when, title, body, repeat: repeat);
    }

    if (prefs.notif(NotifKeys.workouts)) {
      final minutes = prefs.notifMinutes(NotifKeys.workouts, 18 * 60);
      for (var wd = 1; wd <= 7; wd++) {
        if ((prefs.workoutDays & (1 << (wd - 1))) == 0) continue;
        await schedule(nextWeekday(wd, minutes, now), 'Тренировка',
            'Сегодня по плану тренировка', repeat: DateTimeComponents.dayOfWeekAndTime);
      }
    }
    if (prefs.notif(NotifKeys.measurements)) {
      final minutes = prefs.notifMinutes(NotifKeys.measurements, 9 * 60);
      await schedule(nextWeekday(prefs.measurementWeekday, minutes, now),
          'Измерения тела', 'Время еженедельного замера',
          repeat: DateTimeComponents.dayOfWeekAndTime);
    }
    if (prefs.notif(NotifKeys.habits) && habits != null) {
      for (final h in habits.active) {
        final m = h.habit.reminderMinutes;
        if (m == null) continue;
        if (h.habit.scheduleType == 'daily') {
          await schedule(nextDaily(m, now), h.habit.name, 'Отметьте привычку',
              repeat: DateTimeComponents.time);
        } else {
          for (var wd = 1; wd <= 7; wd++) {
            if ((h.habit.weekdays & (1 << (wd - 1))) == 0) continue;
            await schedule(nextWeekday(wd, m, now), h.habit.name,
                'Отметьте привычку', repeat: DateTimeComponents.dayOfWeekAndTime);
          }
        }
      }
    }
    if (prefs.notif(NotifKeys.loans) && finance != null) {
      for (final l in finance.loans) {
        final d = l.loan.nextPaymentDate;
        if (l.loan.closed || d == null) continue;
        final at = DateTime(d.year, d.month, d.day - 1, 10);
        await schedule(at, 'Платёж по кредиту', '${l.loan.name}: платёж завтра');
      }
    }
    if (prefs.notif(NotifKeys.installments) && finance != null) {
      for (final i in finance.installments) {
        final d = i.summary.nextDate;
        if (i.summary.isClosed || d == null) continue;
        final at = DateTime(d.year, d.month, d.day - 1, 10);
        await schedule(at, 'Платёж по рассрочке', '${i.installment.name}: платёж завтра');
      }
    }
    if (prefs.notif(NotifKeys.tasks)) {
      for (final t in tasks) {
        if (t.status == 'done' || t.reminderAt == null) continue;
        await schedule(t.reminderAt!, 'Задача', t.title);
      }
    }
    if (prefs.notif(NotifKeys.goals)) {
      for (final g in goals) {
        if (g.status != 'active' || g.deadline == null) continue;
        final d = Dates.day(g.deadline!);
        await schedule(DateTime(d.year, d.month, d.day - 3, 10), 'Дедлайн цели',
            '«${g.title}» — осталось 3 дня');
      }
    }
  }

  Future<void> cancelAll() async {
    if (!_supported) return;
    await init();
    await _plugin.cancelAll();
  }
}
