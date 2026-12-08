import '../../../data/database/app_database.dart';

/// Движение денег по счёту. Баланс счёта = начальный баланс + Σ движений.
/// Переводы, пополнения депозитов, выдача/возврат личных долгов и покупки
/// акций — движения, но НЕ доходы/расходы.
class AccountFlow {
  const AccountFlow({
    required this.accountId,
    required this.amount,
    required this.date,
    required this.kind,
    required this.title,
    this.sourceId,
  });

  final int accountId;

  /// Со знаком: + поступление на счёт, − списание.
  final int amount;
  final DateTime date;

  /// income | expense | transfer_in | transfer_out | deposit_topup |
  /// deposit_withdrawal | deposit_interest | debt_given | debt_taken |
  /// debt_repaid_to_me | debt_repaid_by_me | invest_buy | invest_sell | dividend
  final String kind;
  final String title;
  final int? sourceId;
}

/// Перевод сумм операций разных модулей в движения по счетам.
class Ledger {
  Ledger._();

  static List<AccountFlow> fromTransactions(
      Iterable<MoneyTransaction> txs, Map<int, String> categoryNames) {
    return [
      for (final t in txs)
        AccountFlow(
          accountId: t.accountId,
          amount: t.type == 'income' ? t.amount : -t.amount,
          date: t.date,
          kind: t.type,
          title: categoryNames[t.categoryId] ?? 'Операция',
          sourceId: t.id,
        ),
    ];
  }

  static List<AccountFlow> fromTransfers(Iterable<AccountTransfer> transfers) {
    final out = <AccountFlow>[];
    for (final t in transfers) {
      out.add(AccountFlow(
          accountId: t.fromAccountId,
          amount: -t.amount,
          date: t.date,
          kind: 'transfer_out',
          title: 'Перевод',
          sourceId: t.id));
      out.add(AccountFlow(
          accountId: t.toAccountId,
          amount: t.amountTo,
          date: t.date,
          kind: 'transfer_in',
          title: 'Перевод',
          sourceId: t.id));
    }
    return out;
  }

  static List<AccountFlow> fromDepositOperations(
      Iterable<DepositOperation> ops) {
    return [
      for (final o in ops)
        if (o.accountId != null)
          AccountFlow(
            accountId: o.accountId!,
            amount: o.type == 'topup' ? -o.amount : o.amount,
            date: o.date,
            kind: o.type == 'topup' ? 'deposit_topup' : 'deposit_withdrawal',
            title: o.type == 'topup' ? 'Пополнение депозита' : 'Снятие с депозита',
            sourceId: o.id,
          ),
    ];
  }

  static List<AccountFlow> fromInterestPayouts(
      Iterable<DepositInterest> items) {
    return [
      for (final i in items)
        if (!i.capitalized && i.payoutAccountId != null)
          AccountFlow(
            accountId: i.payoutAccountId!,
            amount: i.amount,
            date: i.date,
            kind: 'deposit_interest',
            title: 'Проценты по депозиту',
            sourceId: i.id,
          ),
    ];
  }

  static List<AccountFlow> fromDebts(Iterable<PersonalDebt> debts) {
    return [
      for (final d in debts)
        if (d.accountId != null)
          AccountFlow(
            accountId: d.accountId!,
            // Дал в долг — деньги ушли со счёта; взял в долг — пришли.
            amount: d.direction == 'owes_me' ? -d.amount : d.amount,
            date: d.date,
            kind: d.direction == 'owes_me' ? 'debt_given' : 'debt_taken',
            title: d.direction == 'owes_me'
                ? 'Дал в долг: ${d.personName}'
                : 'Взял в долг: ${d.personName}',
            sourceId: d.id,
          ),
    ];
  }

  static List<AccountFlow> fromDebtPayments(
      Iterable<PersonalDebtPayment> payments, Map<int, PersonalDebt> debts) {
    final out = <AccountFlow>[];
    for (final p in payments) {
      final debt = debts[p.debtId];
      if (p.accountId == null || debt == null) continue;
      final toMe = debt.direction == 'owes_me';
      out.add(AccountFlow(
        accountId: p.accountId!,
        amount: toMe ? p.amount : -p.amount,
        date: p.date,
        kind: toMe ? 'debt_repaid_to_me' : 'debt_repaid_by_me',
        title: toMe
            ? 'Возврат долга: ${debt.personName}'
            : 'Вернул долг: ${debt.personName}',
        sourceId: p.id,
      ));
    }
    return out;
  }

  static List<AccountFlow> fromInvestments(
      Iterable<InvestmentTransaction> txs,
      Iterable<Dividend> dividends,
      Map<int, String> tickers) {
    final out = <AccountFlow>[];
    for (final t in txs) {
      if (t.accountId == null) continue;
      final gross = InvestmentMath.gross(t.quantity, t.price);
      final buy = t.type == 'buy';
      out.add(AccountFlow(
        accountId: t.accountId!,
        amount: buy ? -(gross + t.fee) : gross - t.fee,
        date: t.date,
        kind: buy ? 'invest_buy' : 'invest_sell',
        title: '${buy ? 'Покупка' : 'Продажа'} ${tickers[t.positionId] ?? ''}'.trim(),
        sourceId: t.id,
      ));
    }
    for (final d in dividends) {
      if (d.accountId == null) continue;
      out.add(AccountFlow(
        accountId: d.accountId!,
        amount: d.amount,
        date: d.date,
        kind: 'dividend',
        title: 'Дивиденды ${tickers[d.positionId] ?? ''}'.trim(),
        sourceId: d.id,
      ));
    }
    return out;
  }

  /// Баланс каждого счёта: начальный баланс + Σ движений.
  static Map<int, int> balances(
      Iterable<Account> accounts, Iterable<AccountFlow> flows) {
    final result = {for (final a in accounts) a.id: a.initialBalance};
    for (final f in flows) {
      if (result.containsKey(f.accountId)) {
        result[f.accountId] = result[f.accountId]! + f.amount;
      }
    }
    return result;
  }
}

/// Количество бумаг хранится ×10 000.
class InvestmentMath {
  InvestmentMath._();
  static const qtyScale = 10000;

  /// Стоимость лота: количество × цена (с округлением half-up).
  static int gross(int quantity, int price) =>
      _mulDiv(quantity, price, qtyScale);

  static int _mulDiv(int a, int b, int c) {
    final big = BigInt.from(a) * BigInt.from(b);
    final q = big ~/ BigInt.from(c);
    final r = big.remainder(BigInt.from(c));
    return (q + (r * BigInt.two >= BigInt.from(c) ? BigInt.one : BigInt.zero))
        .toInt();
  }
}

/// Доходы, расходы и денежный поток за период.
class CashFlowSummary {
  const CashFlowSummary(this.income, this.expense);
  final int income;
  final int expense;
  int get cashFlow => income - expense;

  /// Норма сбережений (0..1), null — если доходов не было.
  double? get savingsRate => income > 0 ? cashFlow / income : null;
}

class FinanceCalc {
  FinanceCalc._();

  /// Income = Σ доходов, Expense = Σ расходов, Cash Flow = Income − Expense.
  /// Переводы между своими счетами сюда не попадают (они в другой таблице).
  /// [toKzt] — конвертация суммы счёта в KZT; null-результат исключается.
  static CashFlowSummary cashFlow(
    Iterable<MoneyTransaction> txs, {
    DateTime? from,
    DateTime? to,
    int? Function(MoneyTransaction t)? toKzt,
  }) {
    var income = 0;
    var expense = 0;
    for (final t in txs) {
      if (from != null && t.date.isBefore(from)) continue;
      if (to != null && !t.date.isBefore(to)) continue;
      final v = toKzt == null ? t.amount : toKzt(t);
      if (v == null) continue;
      if (t.type == 'income') {
        income += v;
      } else {
        expense += v;
      }
    }
    return CashFlowSummary(income, expense);
  }

  /// Суммы по категориям (для круговой диаграммы и бюджетов).
  static Map<int, int> byCategory(Iterable<MoneyTransaction> txs,
      {required String type}) {
    final m = <int, int>{};
    for (final t in txs) {
      if (t.type != type) continue;
      m[t.categoryId] = (m[t.categoryId] ?? 0) + t.amount;
    }
    return m;
  }

  /// Помесячная динамика: yyyymm -> (income, expense).
  static Map<int, CashFlowSummary> monthly(Iterable<MoneyTransaction> txs) {
    final inc = <int, int>{};
    final exp = <int, int>{};
    for (final t in txs) {
      final k = t.date.year * 100 + t.date.month;
      if (t.type == 'income') {
        inc[k] = (inc[k] ?? 0) + t.amount;
      } else {
        exp[k] = (exp[k] ?? 0) + t.amount;
      }
    }
    final keys = {...inc.keys, ...exp.keys}.toList()..sort();
    return {for (final k in keys) k: CashFlowSummary(inc[k] ?? 0, exp[k] ?? 0)};
  }
}
