import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/errors/domain_exception.dart';
import '../../../core/money/money.dart';
import '../../../core/utils/dates.dart';
import '../../../data/database/app_database.dart';
import '../domain/credit_calc.dart';
import '../domain/deposit_calc.dart';
import '../domain/investment_calc.dart';
import '../domain/ledger.dart';
import '../domain/net_worth.dart';

class DepositView {
  DepositView(this.deposit, this.summary, this.operations, this.interest,
      this.bonuses);
  final Deposit deposit;
  final DepositSummary summary;
  final List<DepositOperation> operations;
  final List<DepositInterest> interest;
  final List<GovernmentBonus> bonuses;
}

class PositionView {
  PositionView(this.position, this.summary, this.trades, this.dividends);
  final InvestmentPosition position;
  final PositionSummary summary;
  final List<InvestmentTransaction> trades;
  final List<Dividend> dividends;
}

class LoanView {
  LoanView(this.loan, this.summary, this.payments);
  final Loan loan;
  final LoanSummary summary;
  final List<LoanPayment> payments;
  bool get overdue => LoanCalc.isOverdue(loan, summary.remaining);
}

class InstallmentView {
  InstallmentView(this.installment, this.summary, this.payments);
  final Installment installment;
  final InstallmentSummary summary;
  final List<InstallmentPayment> payments;
}

class DebtView {
  DebtView(this.debt, this.summary, this.payments);
  final PersonalDebt debt;
  final DebtSummary summary;
  final List<PersonalDebtPayment> payments;
}

/// Полный расчётный срез финансов. Пересобирается при изменении таблиц.
class FinanceSnapshot {
  FinanceSnapshot({
    required this.accounts,
    required this.balances,
    required this.flows,
    required this.categories,
    required this.transactions,
    required this.transfers,
    required this.budgets,
    required this.deposits,
    required this.positions,
    required this.loans,
    required this.installments,
    required this.debts,
    required this.netWorth,
    required this.converter,
  });

  final List<Account> accounts;
  final Map<int, int> balances;
  final List<AccountFlow> flows;
  final List<FinCategory> categories;
  final List<MoneyTransaction> transactions;
  final List<AccountTransfer> transfers;
  final List<Budget> budgets;
  final List<DepositView> deposits;
  final List<PositionView> positions;
  final List<LoanView> loans;
  final List<InstallmentView> installments;
  final List<DebtView> debts;
  final NetWorthResult netWorth;
  final CurrencyConverter converter;

  bool get isEmpty =>
      accounts.isEmpty &&
      deposits.isEmpty &&
      positions.isEmpty &&
      loans.isEmpty &&
      installments.isEmpty &&
      debts.isEmpty;

  Account? account(int? id) {
    if (id == null) return null;
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  FinCategory? category(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String accountCurrency(int accountId) => account(accountId)?.currency ?? 'KZT';

  int? txToKzt(MoneyTransaction t) =>
      converter.toKzt(t.amount, accountCurrency(t.accountId));

  CashFlowSummary cashFlow(DateTime from, DateTime to) =>
      FinanceCalc.cashFlow(transactions, from: from, to: to, toKzt: txToKzt);

  CashFlowSummary get currentMonth {
    final now = DateTime.now();
    return cashFlow(Dates.monthStart(now), Dates.nextMonthStart(now));
  }

  /// Сумма балансов банковских счетов (без наличных), KZT.
  int get bankBalanceKzt {
    var s = 0;
    for (final a in accounts) {
      if (a.archived || a.type == 'cash') continue;
      s += converter.toKzt(balances[a.id] ?? 0, a.currency) ?? 0;
    }
    return s;
  }

  int get liabilitiesKzt => netWorth.liabilities;

  List<FinCategory> categoriesOf(String type) =>
      categories.where((c) => c.type == type && !c.archived).toList();
}

class FinanceRepository {
  FinanceRepository(this.db);
  final AppDatabase db;

  /// Таблицы, изменения которых требуют пересчёта снимка.
  List<TableInfo<Table, dynamic>> get watchedTables => [
        db.accounts,
        db.accountTransfers,
        db.categories,
        db.transactions,
        db.budgets,
        db.deposits,
        db.depositOperations,
        db.depositInterestHistory,
        db.governmentBonusHistory,
        db.investmentPositions,
        db.investmentTransactions,
        db.dividends,
        db.loans,
        db.loanPayments,
        db.installments,
        db.installmentPayments,
        db.personalDebts,
        db.personalDebtPayments,
        db.appSettings,
      ];

  Future<CurrencyConverter> _converter() async {
    final row = await (db.select(db.appSettings)
          ..where((t) => t.key.equals('fx_rates')))
        .getSingleOrNull();
    if (row == null) return CurrencyConverter(const {});
    final map = <String, int>{};
    try {
      final decoded = jsonDecode(row.value) as Map<String, dynamic>;
      decoded.forEach((k, v) {
        if (v is num) map[k] = v.toInt();
      });
    } catch (_) {}
    return CurrencyConverter(map);
  }

  Future<FinanceSnapshot> loadSnapshot() async {
    final accounts = await (db.select(db.accounts)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final categories = await db.select(db.categories).get();
    final txs = await (db.select(db.transactions)
          ..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.id)
          ]))
        .get();
    final transfers = await (db.select(db.accountTransfers)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final budgets = await db.select(db.budgets).get();
    final deposits = await db.select(db.deposits).get();
    final depOps = await (db.select(db.depositOperations)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final depInt = await (db.select(db.depositInterestHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final bonuses = await (db.select(db.governmentBonusHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.year)]))
        .get();
    final positions = await db.select(db.investmentPositions).get();
    final trades = await (db.select(db.investmentTransactions)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final divs = await (db.select(db.dividends)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final loans = await db.select(db.loans).get();
    final loanPays = await (db.select(db.loanPayments)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final insts = await db.select(db.installments).get();
    final instPays = await (db.select(db.installmentPayments)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final debts = await db.select(db.personalDebts).get();
    final debtPays = await (db.select(db.personalDebtPayments)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    final converter = await _converter();

    final catNames = {for (final c in categories) c.id: c.name};
    final tickers = {for (final p in positions) p.id: p.ticker};
    final debtMap = {for (final d in debts) d.id: d};

    final flows = <AccountFlow>[
      ...Ledger.fromTransactions(txs, catNames),
      ...Ledger.fromTransfers(transfers),
      ...Ledger.fromDepositOperations(depOps),
      ...Ledger.fromInterestPayouts(depInt),
      ...Ledger.fromDebts(debts),
      ...Ledger.fromDebtPayments(debtPays, debtMap),
      ...Ledger.fromInvestments(trades, divs, tickers),
    ]..sort((a, b) => b.date.compareTo(a.date));
    final balances = Ledger.balances(accounts, flows);

    final depositViews = [
      for (final d in deposits)
        () {
          final ops = depOps.where((o) => o.depositId == d.id).toList();
          final ints = depInt.where((o) => o.depositId == d.id).toList();
          final bons = bonuses.where((o) => o.depositId == d.id).toList();
          return DepositView(
              d, DepositCalc.summarize(d, ops, ints, bons), ops, ints, bons);
        }()
    ];

    final positionViews = <PositionView>[];
    for (final p in positions) {
      final t = trades.where((x) => x.positionId == p.id).toList();
      final dv = divs.where((x) => x.positionId == p.id).toList();
      positionViews.add(PositionView(p, InvestmentCalc.summarize(p, t, dv), t, dv));
    }

    final loanViews = [
      for (final l in loans)
        () {
          final p = loanPays.where((x) => x.loanId == l.id).toList();
          return LoanView(l, LoanCalc.summarize(l, p), p);
        }()
    ];
    final instViews = [
      for (final i in insts)
        () {
          final p = instPays.where((x) => x.installmentId == i.id).toList();
          return InstallmentView(i, InstallmentCalc.summarize(i, p), p);
        }()
    ];
    final debtViews = [
      for (final d in debts)
        () {
          final p = debtPays.where((x) => x.debtId == d.id).toList();
          return DebtView(d, DebtCalc.summarize(d, p), p);
        }()
    ];

    // ---- Net worth: каждый объект ровно в одной группе ----
    final assets = <BalanceItem>[
      for (final a in accounts)
        if (!a.archived)
          BalanceItem(
              group: a.type == 'cash' ? 'cash' : 'bank',
              title: a.name,
              amount: balances[a.id] ?? 0,
              currency: a.currency),
      for (final d in depositViews)
        if (!d.deposit.closed)
          BalanceItem(
              group: 'deposits',
              title: d.deposit.name,
              amount: d.summary.balance,
              currency: d.deposit.currency),
      for (final p in positionViews)
        if (p.summary.quantity > 0)
          BalanceItem(
              group: 'investments',
              title: p.position.ticker,
              // Без текущей цены — по себестоимости (честнее, чем ноль).
              amount: p.summary.marketValue ?? p.summary.costBasis,
              currency: p.position.currency),
      for (final d in debtViews)
        if (d.debt.direction == 'owes_me' && d.summary.remaining > 0)
          BalanceItem(
              group: 'receivables',
              title: d.debt.personName,
              amount: d.summary.remaining,
              currency: d.debt.currency),
    ];
    final liabilities = <BalanceItem>[
      for (final l in loanViews)
        if (!l.loan.closed && l.summary.remaining > 0)
          BalanceItem(
              group: 'loans',
              title: l.loan.name,
              amount: l.summary.remaining,
              currency: l.loan.currency),
      for (final i in instViews)
        if (!i.installment.closed && i.summary.remaining > 0)
          BalanceItem(
              group: 'installments',
              title: i.installment.name,
              amount: i.summary.remaining,
              currency: 'KZT'),
      for (final d in debtViews)
        if (d.debt.direction == 'i_owe' && d.summary.remaining > 0)
          BalanceItem(
              group: 'payables',
              title: d.debt.personName,
              amount: d.summary.remaining,
              currency: d.debt.currency),
    ];
    final nw = NetWorthCalc.compute(assets, liabilities, converter.toKzt);

    return FinanceSnapshot(
      accounts: accounts,
      balances: balances,
      flows: flows,
      categories: categories,
      transactions: txs,
      transfers: transfers,
      budgets: budgets,
      deposits: depositViews,
      positions: positionViews,
      loans: loanViews,
      installments: instViews,
      debts: debtViews,
      netWorth: nw,
      converter: converter,
    );
  }

  // ------------------------------ Net worth history --------------------------

  Stream<List<NetWorthSnapshot>> watchNetWorthHistory() =>
      (db.select(db.netWorthSnapshots)
            ..orderBy([(t) => OrderingTerm.asc(t.month)]))
          .watch();

  /// Снимок капитала за текущий месяц (перезаписывается до конца месяца).
  Future<void> saveNetWorthSnapshot(NetWorthResult nw, {DateTime? now}) async {
    final d = now ?? DateTime.now();
    final month = d.year * 100 + d.month;
    final existing = await (db.select(db.netWorthSnapshots)
          ..where((t) => t.month.equals(month)))
        .getSingleOrNull();
    if (existing != null &&
        existing.assets == nw.assets &&
        existing.liabilities == nw.liabilities) {
      return;
    }
    await db.into(db.netWorthSnapshots).insertOnConflictUpdate(
          NetWorthSnapshotsCompanion.insert(
            id: existing == null ? const Value.absent() : Value(existing.id),
            month: month,
            assets: nw.assets,
            liabilities: nw.liabilities,
            netWorth: nw.netWorth,
            updatedAt: d,
          ),
        );
  }

  // --------------------------------- Accounts --------------------------------

  Future<int> addAccount({
    required String name,
    String? bank,
    required String type,
    String currency = 'KZT',
    int initialBalance = 0,
    DateTime? createdAt,
  }) {
    if (name.trim().isEmpty) throw DomainException('Укажите название счёта');
    return db.into(db.accounts).insert(AccountsCompanion.insert(
          name: name.trim(),
          bank: Value(bank?.trim().isEmpty ?? true ? null : bank!.trim()),
          type: type,
          currency: Value(currency),
          initialBalance: Value(initialBalance),
          createdAt: createdAt ?? DateTime.now(),
        ));
  }

  Future<void> updateAccount(Account a) => db.update(db.accounts).replace(a);

  /// Удаляет счёт и все его операции/переводы (каскад).
  Future<void> deleteAccount(int id) =>
      (db.delete(db.accounts)..where((t) => t.id.equals(id))).go();

  Future<int> countAccountOperations(int id) async {
    final tx = await (db.select(db.transactions)
          ..where((t) => t.accountId.equals(id)))
        .get();
    final tr = await (db.select(db.accountTransfers)
          ..where((t) => t.fromAccountId.equals(id) | t.toAccountId.equals(id)))
        .get();
    return tx.length + tr.length;
  }

  // ------------------------------- Transactions ------------------------------

  Future<int> addTransaction({
    required String type,
    required int amount,
    required int categoryId,
    required int accountId,
    required DateTime date,
    String? comment,
    String? linkedKind,
  }) {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    if (type != 'income' && type != 'expense') {
      throw DomainException('Неизвестный тип операции');
    }
    return db.into(db.transactions).insert(TransactionsCompanion.insert(
          type: type,
          amount: amount,
          categoryId: categoryId,
          accountId: accountId,
          date: date,
          comment: Value(_clean(comment)),
          linkedKind: Value(linkedKind),
          createdAt: DateTime.now(),
        ));
  }

  Future<void> updateTransaction(MoneyTransaction t) {
    if (t.amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    if (t.linkedKind != null) {
      throw DomainException(
          'Операция создана из платежа — измените её в исходном модуле');
    }
    return db.update(db.transactions).replace(t);
  }

  Future<void> deleteTransaction(int id) async {
    final t = await (db.select(db.transactions)..where((x) => x.id.equals(id)))
        .getSingleOrNull();
    if (t?.linkedKind != null) {
      throw DomainException(
          'Операция создана из платежа — удалите платёж в исходном модуле');
    }
    await (db.delete(db.transactions)..where((x) => x.id.equals(id))).go();
  }

  // --------------------------------- Transfers -------------------------------

  /// Перевод между своими счетами: не доход и не расход.
  Future<int> addTransfer({
    required int fromAccountId,
    required int toAccountId,
    required int amount,
    int? amountTo,
    required DateTime date,
    String? comment,
  }) async {
    if (fromAccountId == toAccountId) {
      throw DomainException('Выберите разные счета');
    }
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    final from = await _account(fromAccountId);
    final to = await _account(toAccountId);
    if (from.currency != to.currency && (amountTo == null || amountTo <= 0)) {
      throw DomainException('Укажите сумму зачисления в валюте ${to.currency}');
    }
    return db.into(db.accountTransfers).insert(AccountTransfersCompanion.insert(
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
          amount: amount,
          amountTo: from.currency == to.currency ? amount : amountTo!,
          date: date,
          comment: Value(_clean(comment)),
        ));
  }

  Future<void> deleteTransfer(int id) =>
      (db.delete(db.accountTransfers)..where((t) => t.id.equals(id))).go();

  Future<Account> _account(int id) async {
    final a = await (db.select(db.accounts)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (a == null) throw DomainException('Счёт не найден');
    return a;
  }

  // -------------------------------- Categories -------------------------------

  Future<int> addCategory(String name, String type) {
    if (name.trim().isEmpty) throw DomainException('Укажите название');
    return db.into(db.categories).insert(
        CategoriesCompanion.insert(name: name.trim(), type: type));
  }

  Future<void> archiveCategory(int id, bool archived) =>
      (db.update(db.categories)..where((t) => t.id.equals(id)))
          .write(CategoriesCompanion(archived: Value(archived)));

  Future<int> _systemCategory(String key) async {
    final c = await (db.select(db.categories)
          ..where((t) => t.systemKey.equals(key)))
        .getSingleOrNull();
    if (c != null) return c.id;
    return db.into(db.categories).insert(CategoriesCompanion.insert(
        name: key == 'loans' ? 'Кредиты' : 'Рассрочки',
        type: 'expense',
        systemKey: Value(key)));
  }

  // ---------------------------------- Budgets --------------------------------

  Future<void> setBudget(int categoryId, int limit, {int month = 0}) async {
    if (limit <= 0) {
      await (db.delete(db.budgets)
            ..where((t) => t.categoryId.equals(categoryId) & t.month.equals(month)))
          .go();
      return;
    }
    await db.into(db.budgets).insert(
          BudgetsCompanion.insert(
              categoryId: categoryId, month: month, limitAmount: limit),
          onConflict: DoUpdate(
              (old) => BudgetsCompanion(limitAmount: Value(limit)),
              target: [db.budgets.categoryId, db.budgets.month]),
        );
  }

  // --------------------------------- Deposits --------------------------------

  Future<int> addDeposit(DepositsCompanion d) {
    if (!d.name.present || d.name.value.trim().isEmpty) {
      throw DomainException('Укажите название');
    }
    return db.into(db.deposits).insert(d);
  }

  Future<void> updateDeposit(Deposit d) => db.update(db.deposits).replace(d);

  Future<void> deleteDeposit(int id) =>
      (db.delete(db.deposits)..where((t) => t.id.equals(id))).go();

  Future<int> addDepositOperation({
    required int depositId,
    required String type,
    required int amount,
    required DateTime date,
    int? accountId,
    String? comment,
  }) async {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    if (type == 'withdrawal') {
      final snap = await loadSnapshot();
      final view = snap.deposits.firstWhere((v) => v.deposit.id == depositId);
      if (amount > view.summary.balance) {
        throw DomainException('Сумма снятия больше остатка депозита');
      }
    }
    return db.into(db.depositOperations).insert(DepositOperationsCompanion.insert(
          depositId: depositId,
          type: type,
          amount: amount,
          date: date,
          accountId: Value(accountId),
          comment: Value(_clean(comment)),
        ));
  }

  Future<void> deleteDepositOperation(int id) =>
      (db.delete(db.depositOperations)..where((t) => t.id.equals(id))).go();

  Future<int> addInterest({
    required int depositId,
    required int amount,
    required DateTime date,
    required bool capitalized,
    int? payoutAccountId,
    String? comment,
  }) {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    return db.into(db.depositInterestHistory).insert(
        DepositInterestHistoryCompanion.insert(
            depositId: depositId,
            amount: amount,
            date: date,
            capitalized: Value(capitalized),
            payoutAccountId: Value(capitalized ? null : payoutAccountId),
            comment: Value(_clean(comment))));
  }

  Future<void> deleteInterest(int id) =>
      (db.delete(db.depositInterestHistory)..where((t) => t.id.equals(id))).go();

  /// Сохраняет условия госпремии за год и пересчитывает предварительную сумму.
  Future<void> saveGovernmentBonus({
    required int depositId,
    required int year,
    required int percentBps,
    required int annualLimit,
    int? actualAmount,
    DateTime? accruedDate,
    String? comment,
  }) async {
    if (percentBps < 0 || annualLimit < 0) {
      throw DomainException('Процент и лимит не могут быть отрицательными');
    }
    final deposit = await (db.select(db.deposits)
          ..where((t) => t.id.equals(depositId)))
        .getSingle();
    final ops = await (db.select(db.depositOperations)
          ..where((t) => t.depositId.equals(depositId)))
        .get();
    final contributions = OtbasyCalc.contributionsInYear(deposit, ops, year);
    final calculated = OtbasyCalc.estimateBonus(
        contributions: contributions,
        annualLimit: annualLimit,
        percentBps: percentBps);
    await db.into(db.governmentBonusHistory).insert(
          GovernmentBonusHistoryCompanion.insert(
            depositId: depositId,
            year: year,
            percentBps: percentBps,
            annualLimit: annualLimit,
            calculatedAmount: Value(calculated),
            actualAmount: Value(actualAmount),
            accruedDate: Value(actualAmount == null ? null : (accruedDate ?? DateTime.now())),
            comment: Value(_clean(comment)),
          ),
          onConflict: DoUpdate(
            (old) => GovernmentBonusHistoryCompanion(
              percentBps: Value(percentBps),
              annualLimit: Value(annualLimit),
              calculatedAmount: Value(calculated),
              actualAmount: Value(actualAmount),
              accruedDate: Value(
                  actualAmount == null ? null : (accruedDate ?? DateTime.now())),
              comment: Value(_clean(comment)),
            ),
            target: [
              db.governmentBonusHistory.depositId,
              db.governmentBonusHistory.year
            ],
          ),
        );
  }

  Future<void> deleteGovernmentBonus(int id) =>
      (db.delete(db.governmentBonusHistory)..where((t) => t.id.equals(id))).go();

  // -------------------------------- Investments ------------------------------

  Future<int> addPosition({
    required String company,
    required String ticker,
    String? exchange,
    String currency = 'KZT',
    int? currentPrice,
  }) {
    if (ticker.trim().isEmpty) throw DomainException('Укажите тикер');
    return db.into(db.investmentPositions).insert(
        InvestmentPositionsCompanion.insert(
            company: company.trim().isEmpty ? ticker.trim() : company.trim(),
            ticker: ticker.trim().toUpperCase(),
            exchange: Value(_clean(exchange)),
            currency: Value(currency),
            currentPrice: Value(currentPrice),
            priceUpdatedAt: Value(currentPrice == null ? null : DateTime.now()),
            createdAt: DateTime.now()));
  }

  Future<void> updatePosition(InvestmentPosition p) =>
      db.update(db.investmentPositions).replace(p);

  Future<void> updatePrice(int positionId, int price) =>
      (db.update(db.investmentPositions)..where((t) => t.id.equals(positionId)))
          .write(InvestmentPositionsCompanion(
              currentPrice: Value(price), priceUpdatedAt: Value(DateTime.now())));

  Future<void> deletePosition(int id) =>
      (db.delete(db.investmentPositions)..where((t) => t.id.equals(id))).go();

  Future<int> addTrade({
    required int positionId,
    required String type,
    required int quantity,
    required int price,
    int fee = 0,
    required DateTime date,
    int? accountId,
    String? comment,
  }) async {
    if (quantity <= 0) throw DomainException('Количество должно быть больше нуля');
    if (price <= 0) throw DomainException('Цена должна быть больше нуля');
    if (fee < 0) throw DomainException('Комиссия не может быть отрицательной');
    return db.transaction(() async {
      final id = await db.into(db.investmentTransactions).insert(
          InvestmentTransactionsCompanion.insert(
              positionId: positionId,
              type: type,
              quantity: quantity,
              price: price,
              fee: Value(fee),
              date: date,
              accountId: Value(accountId),
              comment: Value(_clean(comment))));
      await _validatePosition(positionId);
      return id;
    });
  }

  Future<void> deleteTrade(int id) async {
    await db.transaction(() async {
      final t = await (db.select(db.investmentTransactions)
            ..where((x) => x.id.equals(id)))
          .getSingle();
      await (db.delete(db.investmentTransactions)..where((x) => x.id.equals(id)))
          .go();
      await _validatePosition(t.positionId);
    });
  }

  /// Хронологическая проверка: нельзя продать больше, чем куплено к дате.
  Future<void> _validatePosition(int positionId) async {
    final p = await (db.select(db.investmentPositions)
          ..where((t) => t.id.equals(positionId)))
        .getSingle();
    final trades = await (db.select(db.investmentTransactions)
          ..where((t) => t.positionId.equals(positionId)))
        .get();
    try {
      InvestmentCalc.summarize(p, trades, const []);
    } on StateError {
      throw DomainException(
          'Операция приводит к продаже большего количества, чем было куплено');
    }
  }

  Future<int> addDividend({
    required int positionId,
    required int amount,
    int tax = 0,
    required DateTime date,
    int? accountId,
    String? comment,
  }) {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    return db.into(db.dividends).insert(DividendsCompanion.insert(
        positionId: positionId,
        amount: amount,
        tax: Value(tax),
        date: date,
        accountId: Value(accountId),
        comment: Value(_clean(comment))));
  }

  Future<void> deleteDividend(int id) =>
      (db.delete(db.dividends)..where((t) => t.id.equals(id))).go();

  // ----------------------------------- Loans ---------------------------------

  Future<int> addLoan(LoansCompanion l) {
    if (!l.name.present || l.name.value.trim().isEmpty) {
      throw DomainException('Укажите название');
    }
    if (l.startBalance.value <= 0) {
      throw DomainException('Остаток долга должен быть больше нуля');
    }
    return db.into(db.loans).insert(l);
  }

  Future<void> updateLoan(Loan l) => db.update(db.loans).replace(l);

  Future<void> deleteLoan(int id) async {
    await db.transaction(() async {
      final pays = await (db.select(db.loanPayments)
            ..where((t) => t.loanId.equals(id)))
          .get();
      for (final p in pays) {
        if (p.transactionId != null) {
          await (db.delete(db.transactions)
                ..where((t) => t.id.equals(p.transactionId!)))
              .go();
        }
      }
      await (db.delete(db.loans)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Платёж по кредиту. Если указан счёт — создаётся расход «Кредиты».
  /// [kind]: regular — по графику, partial — частичное досрочное,
  /// early — полное досрочное погашение.
  Future<void> payLoan({
    required int loanId,
    required int amount,
    required DateTime date,
    required String kind,
    int? accountId,
    int? principalOverride,
    String? comment,
  }) async {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    await db.transaction(() async {
      final loan =
          await (db.select(db.loans)..where((t) => t.id.equals(loanId))).getSingle();
      final pays = await (db.select(db.loanPayments)
            ..where((t) => t.loanId.equals(loanId)))
          .get();
      final remaining = LoanCalc.summarize(loan, pays).remaining;
      if (remaining <= 0) throw DomainException('Кредит уже погашен');
      var split = LoanCalc.split(
          amount: amount, remaining: remaining, rateBps: loan.rateBps, kind: kind);
      if (principalOverride != null) {
        if (principalOverride < 0 || principalOverride > amount) {
          throw DomainException('Некорректная доля основного долга');
        }
        final p = principalOverride > remaining ? remaining : principalOverride;
        split = PaymentSplit(p, amount - p);
      }
      if (kind == 'early' && split.principal < remaining) {
        throw DomainException(
            'Для полного погашения нужно не меньше ${Money.format(remaining, currency: loan.currency)}');
      }
      int? txId;
      if (accountId != null) {
        txId = await addTransaction(
          type: 'expense',
          amount: amount,
          categoryId: await _systemCategory('loans'),
          accountId: accountId,
          date: date,
          comment: 'Платёж: ${loan.name}',
          linkedKind: 'loan_payment',
        );
      }
      await db.into(db.loanPayments).insert(LoanPaymentsCompanion.insert(
            loanId: loanId,
            date: date,
            amount: amount,
            principalPart: split.principal,
            interestPart: split.interest,
            kind: kind,
            transactionId: Value(txId),
            comment: Value(_clean(comment)),
          ));
      final newRemaining = remaining - split.principal;
      DateTime? next = loan.nextPaymentDate;
      if (kind == 'regular' && next != null) next = Dates.addMonths(next, 1);
      await (db.update(db.loans)..where((t) => t.id.equals(loanId))).write(
          LoansCompanion(
              nextPaymentDate: Value(newRemaining <= 0 ? null : next),
              closed: Value(newRemaining <= 0)));
    });
  }

  Future<void> deleteLoanPayment(int id) async {
    await db.transaction(() async {
      final p = await (db.select(db.loanPayments)..where((t) => t.id.equals(id)))
          .getSingle();
      final loan = await (db.select(db.loans)..where((t) => t.id.equals(p.loanId)))
          .getSingle();
      await (db.delete(db.loanPayments)..where((t) => t.id.equals(id))).go();
      if (p.transactionId != null) {
        await (db.delete(db.transactions)
              ..where((t) => t.id.equals(p.transactionId!)))
            .go();
      }
      DateTime? next = loan.nextPaymentDate;
      if (p.kind == 'regular' && next != null) next = Dates.addMonths(next, -1);
      await (db.update(db.loans)..where((t) => t.id.equals(loan.id))).write(
          LoansCompanion(
              closed: const Value(false),
              nextPaymentDate: Value(next ?? p.date)));
    });
  }

  // -------------------------------- Installments -----------------------------

  Future<int> addInstallment(InstallmentsCompanion i) {
    if (!i.name.present || i.name.value.trim().isEmpty) {
      throw DomainException('Укажите название покупки');
    }
    if (i.months.value <= 0) throw DomainException('Срок должен быть больше нуля');
    if (i.totalPrice.value <= 0) throw DomainException('Укажите стоимость');
    final down = i.downPayment.present ? i.downPayment.value : 0;
    if (down >= i.totalPrice.value) {
      throw DomainException('Первоначальный взнос не меньше стоимости');
    }
    return db.into(db.installments).insert(i);
  }

  Future<void> updateInstallment(Installment i) =>
      db.update(db.installments).replace(i);

  Future<void> deleteInstallment(int id) async {
    await db.transaction(() async {
      final pays = await (db.select(db.installmentPayments)
            ..where((t) => t.installmentId.equals(id)))
          .get();
      for (final p in pays) {
        if (p.transactionId != null) {
          await (db.delete(db.transactions)
                ..where((t) => t.id.equals(p.transactionId!)))
              .go();
        }
      }
      await (db.delete(db.installments)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<void> payInstallment({
    required int installmentId,
    required int amount,
    required DateTime date,
    bool early = false,
    int? accountId,
  }) async {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    await db.transaction(() async {
      final inst = await (db.select(db.installments)
            ..where((t) => t.id.equals(installmentId)))
          .getSingle();
      final pays = await (db.select(db.installmentPayments)
            ..where((t) => t.installmentId.equals(installmentId)))
          .get();
      final s = InstallmentCalc.summarize(inst, pays);
      if (s.remaining <= 0) throw DomainException('Рассрочка уже закрыта');
      if (amount > s.remaining) {
        throw DomainException(
            'Сумма больше остатка (${Money.format(s.remaining)})');
      }
      if (early && amount != s.remaining) {
        throw DomainException('Для досрочного закрытия внесите весь остаток');
      }
      int? txId;
      if (accountId != null) {
        txId = await addTransaction(
          type: 'expense',
          amount: amount,
          categoryId: await _systemCategory('installments'),
          accountId: accountId,
          date: date,
          comment: 'Рассрочка: ${inst.name}',
          linkedKind: 'installment_payment',
        );
      }
      await db.into(db.installmentPayments).insert(
          InstallmentPaymentsCompanion.insert(
              installmentId: installmentId,
              date: date,
              amount: amount,
              kind: Value(early ? 'early' : 'regular'),
              transactionId: Value(txId)));
      if (amount == s.remaining) {
        await (db.update(db.installments)
              ..where((t) => t.id.equals(installmentId)))
            .write(const InstallmentsCompanion(closed: Value(true)));
      }
    });
  }

  Future<void> deleteInstallmentPayment(int id) async {
    await db.transaction(() async {
      final p = await (db.select(db.installmentPayments)
            ..where((t) => t.id.equals(id)))
          .getSingle();
      await (db.delete(db.installmentPayments)..where((t) => t.id.equals(id)))
          .go();
      if (p.transactionId != null) {
        await (db.delete(db.transactions)
              ..where((t) => t.id.equals(p.transactionId!)))
            .go();
      }
      await (db.update(db.installments)
            ..where((t) => t.id.equals(p.installmentId)))
          .write(const InstallmentsCompanion(closed: Value(false)));
    });
  }

  // ------------------------------ Personal debts -----------------------------

  Future<int> addDebt({
    required String direction,
    required String personName,
    required int amount,
    String currency = 'KZT',
    required DateTime date,
    DateTime? dueDate,
    String? comment,
    int? accountId,
  }) {
    if (personName.trim().isEmpty) throw DomainException('Укажите имя');
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    return db.into(db.personalDebts).insert(PersonalDebtsCompanion.insert(
          direction: direction,
          personName: personName.trim(),
          amount: amount,
          currency: Value(currency),
          date: date,
          dueDate: Value(dueDate),
          comment: Value(_clean(comment)),
          accountId: Value(accountId),
        ));
  }

  Future<void> updateDebt(PersonalDebt d) =>
      db.update(db.personalDebts).replace(d);

  Future<void> deleteDebt(int id) =>
      (db.delete(db.personalDebts)..where((t) => t.id.equals(id))).go();

  Future<void> addDebtPayment({
    required int debtId,
    required int amount,
    required DateTime date,
    int? accountId,
    String? comment,
  }) async {
    if (amount <= 0) throw DomainException('Сумма должна быть больше нуля');
    final debt = await (db.select(db.personalDebts)
          ..where((t) => t.id.equals(debtId)))
        .getSingle();
    final pays = await (db.select(db.personalDebtPayments)
          ..where((t) => t.debtId.equals(debtId)))
        .get();
    final s = DebtCalc.summarize(debt, pays);
    if (amount > s.remaining) {
      throw DomainException(
          'Сумма больше остатка (${Money.format(s.remaining, currency: debt.currency)})');
    }
    await db.into(db.personalDebtPayments).insert(
        PersonalDebtPaymentsCompanion.insert(
            debtId: debtId,
            amount: amount,
            date: date,
            accountId: Value(accountId),
            comment: Value(_clean(comment))));
  }

  Future<void> deleteDebtPayment(int id) =>
      (db.delete(db.personalDebtPayments)..where((t) => t.id.equals(id))).go();

  static String? _clean(String? s) =>
      s == null || s.trim().isEmpty ? null : s.trim();
}
