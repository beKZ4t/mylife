import '../../../core/money/money.dart';
import '../../../data/database/app_database.dart';

class DepositSummary {
  const DepositSummary({
    required this.balance,
    required this.contributed,
    required this.withdrawn,
    required this.interestCapitalized,
    required this.interestPaidOut,
    required this.governmentBonusActual,
  });

  /// Текущая сумма на депозите: только фактические деньги.
  final int balance;
  final int contributed;
  final int withdrawn;
  final int interestCapitalized;
  final int interestPaidOut;

  /// Только фактически начисленная госпремия (не прогноз).
  final int governmentBonusActual;

  int get totalInterest => interestCapitalized + interestPaidOut;

  /// Доходность: (проценты + фактическая премия) / вложенное.
  double? get yieldRatio {
    final invested = contributed - withdrawn;
    if (invested <= 0) return null;
    return (totalInterest + governmentBonusActual) / invested;
  }
}

class ForecastPoint {
  const ForecastPoint(this.date, this.balance);
  final DateTime date;
  final int balance;
}

class DepositCalc {
  DepositCalc._();

  static DepositSummary summarize(
    Deposit d,
    Iterable<DepositOperation> ops,
    Iterable<DepositInterest> interest,
    Iterable<GovernmentBonus> bonuses,
  ) {
    var contributed = d.initialAmount;
    var withdrawn = 0;
    for (final o in ops) {
      if (o.type == 'topup') {
        contributed += o.amount;
      } else {
        withdrawn += o.amount;
      }
    }
    var cap = 0;
    var paid = 0;
    for (final i in interest) {
      if (i.capitalized) {
        cap += i.amount;
      } else {
        paid += i.amount;
      }
    }
    var bonus = 0;
    for (final b in bonuses) {
      bonus += b.actualAmount ?? 0;
    }
    return DepositSummary(
      balance: contributed - withdrawn + cap + bonus,
      contributed: contributed,
      withdrawn: withdrawn,
      interestCapitalized: cap,
      interestPaidOut: paid,
      governmentBonusActual: bonus,
    );
  }

  /// Месячные проценты: balance × ставка / 12, целочисленно.
  static int monthlyInterest(int balance, int rateBps) =>
      Money.mulDiv(balance, rateBps, 120000);

  /// Прогноз накоплений по месяцам. Капитализация — проценты прибавляются
  /// к телу; без капитализации — копятся отдельно и в баланс не входят.
  /// Это оценка, а не обещание банка.
  static List<ForecastPoint> forecast({
    required int startBalance,
    required int rateBps,
    required int monthlyTopUp,
    required bool capitalization,
    required DateTime from,
    required int months,
  }) {
    final points = <ForecastPoint>[];
    var balance = startBalance;
    for (var m = 1; m <= months; m++) {
      final interest = monthlyInterest(balance, rateBps);
      if (capitalization) balance += interest;
      balance += monthlyTopUp;
      points.add(ForecastPoint(_addMonths(from, m), balance));
    }
    return points;
  }

  static DateTime _addMonths(DateTime d, int m) =>
      DateTime(d.year, d.month + m, 1);
}

/// Государственная премия Отбасы банка. Процент и лимит не зашиты —
/// приходят из настроек года ([GovernmentBonus]).
class OtbasyCalc {
  OtbasyCalc._();

  /// Взносы за календарный год (включая сумму открытия, если открыт в этом году).
  static int contributionsInYear(
      Deposit d, Iterable<DepositOperation> ops, int year) {
    var sum = d.openDate.year == year ? d.initialAmount : 0;
    for (final o in ops) {
      if (o.type == 'topup' && o.date.year == year) sum += o.amount;
    }
    return sum;
  }

  /// Предварительная премия = min(взносы, лимит) × процент.
  /// Это расчётная величина; реальной становится только actualAmount.
  static int estimateBonus({
    required int contributions,
    required int annualLimit,
    required int percentBps,
  }) {
    if (contributions <= 0 || percentBps <= 0) return 0;
    final base =
        annualLimit > 0 && contributions > annualLimit ? annualLimit : contributions;
    return Money.applyBps(base, percentBps);
  }

  /// Сколько ещё можно внести в этом году с премией.
  static int remainingLimit(int contributions, int annualLimit) {
    final r = annualLimit - contributions;
    return r > 0 ? r : 0;
  }

  /// Через сколько месяцев будет достигнута цель (null — не достигается за 50 лет).
  /// Учитывает вознаграждение банка; прогнозная премия НЕ учитывается,
  /// если [includeProjectedBonus] = false.
  static int? monthsToGoal({
    required int balance,
    required int goal,
    required int monthlyTopUp,
    required int rateBps,
    int projectedAnnualBonus = 0,
    bool includeProjectedBonus = false,
  }) {
    if (balance >= goal) return 0;
    var b = balance;
    for (var m = 1; m <= 600; m++) {
      b += DepositCalc.monthlyInterest(b, rateBps) + monthlyTopUp;
      if (includeProjectedBonus && m % 12 == 0) b += projectedAnnualBonus;
      if (b >= goal) return m;
    }
    return null;
  }
}
