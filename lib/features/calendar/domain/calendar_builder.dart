import '../../../core/money/money.dart';
import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/credit_calc.dart';
import '../../fitness/data/fitness_repository.dart';
import '../../fitness/domain/fitness_calc.dart';
import '../../habits/data/habits_repository.dart';

enum CalendarEventType {
  workout,
  measurement,
  loanPayment,
  installmentPayment,
  depositTopUp,
  task,
  habits,
}

extension CalendarEventTypeLabel on CalendarEventType {
  String get label => switch (this) {
        CalendarEventType.workout => 'Тренировки',
        CalendarEventType.measurement => 'Измерения',
        CalendarEventType.loanPayment => 'Кредиты',
        CalendarEventType.installmentPayment => 'Рассрочки',
        CalendarEventType.depositTopUp => 'Депозиты',
        CalendarEventType.task => 'Задачи',
        CalendarEventType.habits => 'Привычки',
      };
}

class CalendarEvent {
  const CalendarEvent({
    required this.date,
    required this.type,
    required this.title,
    this.subtitle,
    this.done = false,
    this.planned = false,
    this.route,
    required this.uid,
  });
  final DateTime date;
  final CalendarEventType type;
  final String title;
  final String? subtitle;

  /// Событие выполнено/оплачено.
  final bool done;

  /// Плановое событие (будущий платёж/пополнение), а не факт.
  final bool planned;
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
    FinanceSnapshot? finance,
    FitnessSnapshot? fitness,
    HabitsSnapshot? habits,
    List<Task> tasks = const [],
    DateTime? today,
  }) {
    final t = today ?? Dates.today();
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

    if (finance != null) {
      // ---- Кредиты: факт оплат + будущий график ----
      for (final l in finance.loans) {
        for (final p in l.payments) {
          add(CalendarEvent(
            date: Dates.day(p.date),
            type: CalendarEventType.loanPayment,
            title: l.loan.name,
            subtitle: 'Оплачено ${Money.format(p.amount, currency: l.loan.currency)}',
            done: true,
            route: '/finance/loans/${l.loan.id}',
            uid: 'loanpay:${p.id}',
          ));
        }
        if (!l.loan.closed && l.loan.nextPaymentDate != null && l.summary.remaining > 0) {
          final rows = LoanCalc.schedule(
            remaining: l.summary.remaining,
            rateBps: l.loan.rateBps,
            monthlyPayment: l.loan.monthlyPayment,
            firstDate: l.loan.nextPaymentDate!,
          );
          final dates = rows.isEmpty
              ? [l.loan.nextPaymentDate!]
              : rows.map((r) => r.date).toList();
          for (var i = 0; i < dates.length; i++) {
            final d = Dates.day(dates[i]);
            if (!d.isBefore(to)) break;
            add(CalendarEvent(
              date: d,
              type: CalendarEventType.loanPayment,
              title: l.loan.name,
              subtitle: d.isBefore(t)
                  ? 'Просрочен платёж'
                  : 'Платёж ${Money.format(rows.isEmpty ? l.loan.monthlyPayment : rows[i].payment, currency: l.loan.currency)}',
              planned: true,
              route: '/finance/loans/${l.loan.id}',
              uid: 'loanplan:${l.loan.id}:${Dates.key(d)}',
            ));
          }
        }
      }

      // ---- Рассрочки: каждая плановая дата один раз; оплачена/нет ----
      for (final iv in finance.installments) {
        final inst = iv.installment;
        for (var i = 0; i < inst.months; i++) {
          final d = Dates.day(Dates.addMonths(inst.firstPaymentDate, i));
          if (!d.isBefore(to)) break;
          final paid = i < iv.summary.paymentsMade || iv.summary.isClosed;
          add(CalendarEvent(
            date: d,
            type: CalendarEventType.installmentPayment,
            title: inst.name,
            subtitle: paid
                ? 'Оплачено'
                : (d.isBefore(t)
                    ? 'Просрочено ${Money.format(inst.monthlyPayment)}'
                    : 'Платёж ${Money.format(inst.monthlyPayment)}'),
            done: paid,
            planned: !paid,
            route: '/finance/installments/${inst.id}',
            uid: 'inst:${inst.id}:$i',
          ));
        }
      }

      // ---- Депозиты: факт пополнений + план (если в месяце ещё не было) ----
      for (final dv in finance.deposits) {
        final topupMonths = <int>{};
        for (final o in dv.operations) {
          if (o.type != 'topup') continue;
          topupMonths.add(o.date.year * 100 + o.date.month);
          add(CalendarEvent(
            date: Dates.day(o.date),
            type: CalendarEventType.depositTopUp,
            title: dv.deposit.name,
            subtitle: 'Пополнение ${Money.format(o.amount, currency: dv.deposit.currency)}',
            done: true,
            route: '/finance/deposits/${dv.deposit.id}',
            uid: 'depop:${o.id}',
          ));
        }
        final dep = dv.deposit;
        if (!dep.closed && dep.monthlyTopUp > 0 && dep.topUpDay != null) {
          var m = DateTime(from.year, from.month);
          while (m.isBefore(to)) {
            final last = DateTime(m.year, m.month + 1, 0).day;
            final d = DateTime(m.year, m.month, dep.topUpDay! > last ? last : dep.topUpDay!);
            final ym = d.year * 100 + d.month;
            final afterEnd = dep.endDate != null && d.isAfter(dep.endDate!);
            if (!d.isBefore(t) && !topupMonths.contains(ym) && !afterEnd &&
                !d.isBefore(Dates.day(dep.openDate))) {
              add(CalendarEvent(
                date: d,
                type: CalendarEventType.depositTopUp,
                title: dep.name,
                subtitle: 'План: ${Money.format(dep.monthlyTopUp, currency: dep.currency)}',
                planned: true,
                route: '/finance/deposits/${dep.id}',
                uid: 'depplan:${dep.id}:$ym',
              ));
            }
            m = DateTime(m.year, m.month + 1);
          }
        }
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

    // ---- Привычки: одна сводная запись на день (не по событию на привычку) ----
    if (habits != null && habits.active.isNotEmpty) {
      var d = Dates.day(from);
      final end = to.isAfter(t.add(const Duration(days: 1)))
          ? t.add(const Duration(days: 1))
          : to;
      while (d.isBefore(end)) {
        final sched = habits.active
            .where((h) => h.scheduledOn(d) && !d.isBefore(Dates.day(h.habit.createdAt)))
            .toList();
        if (sched.isNotEmpty) {
          final done = sched.where((h) => h.doneOn(d)).length;
          add(CalendarEvent(
            date: d,
            type: CalendarEventType.habits,
            title: 'Привычки',
            subtitle: '$done из ${sched.length}',
            done: done == sched.length,
            route: '/habits',
            uid: 'habits:${Dates.key(d)}',
          ));
        }
        d = DateTime(d.year, d.month, d.day + 1);
      }
    }

    final list = out.values.toList()
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.type.index.compareTo(b.type.index);
      });
    return list;
  }
}
