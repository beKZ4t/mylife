import '../../../core/money/money.dart';
import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';

// ================================== LOANS ===================================

class LoanScheduleRow {
  const LoanScheduleRow({
    required this.date,
    required this.payment,
    required this.interest,
    required this.principal,
    required this.remainingAfter,
  });
  final DateTime date;
  final int payment;
  final int interest;
  final int principal;
  final int remainingAfter;
}

class LoanSummary {
  const LoanSummary({
    required this.remaining,
    required this.paidTotal,
    required this.paidPrincipal,
    required this.paidInterest,
    required this.paymentsCount,
  });
  final int remaining;
  final int paidTotal;
  final int paidPrincipal;
  final int paidInterest;
  final int paymentsCount;
}

class PaymentSplit {
  const PaymentSplit(this.principal, this.interest);
  final int principal;
  final int interest;
}

class LoanCalc {
  LoanCalc._();

  static LoanSummary summarize(Loan loan, Iterable<LoanPayment> payments) {
    var principal = 0;
    var interest = 0;
    var total = 0;
    var count = 0;
    for (final p in payments) {
      principal += p.principalPart;
      interest += p.interestPart;
      total += p.amount;
      count++;
    }
    final remaining = loan.startBalance - principal;
    return LoanSummary(
      remaining: remaining < 0 ? 0 : remaining,
      paidTotal: total,
      paidPrincipal: principal,
      paidInterest: interest,
      paymentsCount: count,
    );
  }

  /// Проценты за месяц на остаток (годовая ставка / 12).
  static int monthlyInterest(int remaining, int rateBps) =>
      Money.mulDiv(remaining, rateBps, 120000);

  /// Разбивка платежа. Регулярный: сначала проценты, остальное — тело.
  /// Частичное/досрочное погашение: целиком в тело долга.
  static PaymentSplit split({
    required int amount,
    required int remaining,
    required int rateBps,
    required String kind,
  }) {
    if (kind != 'regular') {
      final p = amount > remaining ? remaining : amount;
      return PaymentSplit(p, amount - p);
    }
    var interest = monthlyInterest(remaining, rateBps);
    if (interest > amount) interest = amount;
    var principal = amount - interest;
    if (principal > remaining) principal = remaining;
    return PaymentSplit(principal, amount - principal);
  }

  /// График будущих платежей (аннуитет с фиксированным платежом).
  /// Пустой список, если платёж не покрывает проценты (долг не гасится).
  static List<LoanScheduleRow> schedule({
    required int remaining,
    required int rateBps,
    required int monthlyPayment,
    required DateTime firstDate,
    int maxRows = 600,
  }) {
    final rows = <LoanScheduleRow>[];
    var rest = remaining;
    if (monthlyPayment <= 0) return rows;
    for (var i = 0; i < maxRows && rest > 0; i++) {
      final interest = monthlyInterest(rest, rateBps);
      if (monthlyPayment <= interest) return const [];
      var principal = monthlyPayment - interest;
      var payment = monthlyPayment;
      if (principal >= rest) {
        principal = rest;
        payment = principal + interest;
      }
      rest -= principal;
      rows.add(LoanScheduleRow(
        date: Dates.addMonths(firstDate, i),
        payment: payment,
        interest: interest,
        principal: principal,
        remainingAfter: rest,
      ));
    }
    return rows;
  }

  static bool isOverdue(Loan loan, int remaining, {DateTime? today}) {
    final t = today ?? Dates.today();
    return !loan.closed &&
        remaining > 0 &&
        loan.nextPaymentDate != null &&
        Dates.day(loan.nextPaymentDate!).isBefore(t);
  }
}

// =============================== INSTALLMENTS ===============================

class InstallmentSummary {
  const InstallmentSummary({
    required this.paid,
    required this.remaining,
    required this.paymentsMade,
    required this.paymentsLeft,
    required this.nextDate,
    required this.overduePayments,
  });
  final int paid;
  final int remaining;
  final int paymentsMade;
  final int paymentsLeft;
  final DateTime? nextDate;
  final int overduePayments;
  bool get isClosed => remaining <= 0;
  bool get isOverdue => overduePayments > 0;
}

class InstallmentCalc {
  InstallmentCalc._();

  static InstallmentSummary summarize(
      Installment inst, Iterable<InstallmentPayment> payments,
      {DateTime? today}) {
    final t = today ?? Dates.today();
    var paid = 0;
    for (final p in payments) {
      paid += p.amount;
    }
    final financed = inst.totalPrice - inst.downPayment;
    var remaining = financed - paid;
    if (remaining < 0) remaining = 0;

    // Сколько платежей фактически покрыто деньгами.
    final covered = inst.monthlyPayment <= 0
        ? 0
        : (remaining == 0 ? inst.months : paid ~/ inst.monthlyPayment);
    final made = covered > inst.months ? inst.months : covered;
    final left = remaining == 0
        ? 0
        : (inst.monthlyPayment <= 0
            ? 0
            : (remaining + inst.monthlyPayment - 1) ~/ inst.monthlyPayment);

    DateTime? next;
    var overdue = 0;
    if (remaining > 0) {
      next = Dates.addMonths(inst.firstPaymentDate, made);
      // Сколько плановых дат уже наступило.
      var due = 0;
      for (var i = 0; i < inst.months; i++) {
        if (!Dates.day(Dates.addMonths(inst.firstPaymentDate, i)).isAfter(t)) {
          due++;
        }
      }
      // Строго просрочены: дата прошла (не сегодня) и не покрыто.
      var strictlyDue = 0;
      for (var i = 0; i < inst.months; i++) {
        if (Dates.day(Dates.addMonths(inst.firstPaymentDate, i)).isBefore(t)) {
          strictlyDue++;
        }
      }
      overdue = strictlyDue - made;
      if (overdue < 0) overdue = 0;
      if (due == 0) overdue = 0;
    }
    return InstallmentSummary(
      paid: paid,
      remaining: remaining,
      paymentsMade: made,
      paymentsLeft: left,
      nextDate: next,
      overduePayments: overdue,
    );
  }
}

// ============================== PERSONAL DEBTS ==============================

enum DebtStatus { open, partial, overdue, closed, forgiven }

extension DebtStatusLabel on DebtStatus {
  String get label => switch (this) {
        DebtStatus.open => 'Открыт',
        DebtStatus.partial => 'Частично возвращён',
        DebtStatus.overdue => 'Просрочен',
        DebtStatus.closed => 'Закрыт',
        DebtStatus.forgiven => 'Списан',
      };
}

class DebtSummary {
  const DebtSummary(this.returned, this.remaining, this.status);
  final int returned;
  final int remaining;
  final DebtStatus status;
}

class DebtCalc {
  DebtCalc._();

  static DebtSummary summarize(
      PersonalDebt d, Iterable<PersonalDebtPayment> payments,
      {DateTime? today}) {
    final t = today ?? Dates.today();
    var returned = 0;
    for (final p in payments) {
      returned += p.amount;
    }
    var remaining = d.amount - returned;
    if (remaining < 0) remaining = 0;
    DebtStatus status;
    if (d.forgiven) {
      status = DebtStatus.forgiven;
      remaining = 0;
    } else if (remaining == 0) {
      status = DebtStatus.closed;
    } else if (d.dueDate != null && Dates.day(d.dueDate!).isBefore(t)) {
      status = DebtStatus.overdue;
    } else if (returned > 0) {
      status = DebtStatus.partial;
    } else {
      status = DebtStatus.open;
    }
    return DebtSummary(returned, remaining, status);
  }
}
