import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/errors/domain_exception.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/finance/data/finance_repository.dart';
import 'package:mylife/features/finance/domain/credit_calc.dart';
import 'package:mylife/features/finance/domain/deposit_calc.dart';
import 'package:mylife/features/finance/domain/investment_calc.dart';

import 'helpers.dart';

const kzt = 100; // 1 ₸ в тиынах

void main() {
  late AppDatabase db;
  late FinanceRepository repo;
  late int expenseCat;
  late int incomeCat;

  setUp(() async {
    db = newTestDb();
    repo = FinanceRepository(db);
    final cats = await db.select(db.categories).get();
    expenseCat = cats.firstWhere((c) => c.type == 'expense').id;
    incomeCat = cats.firstWhere((c) => c.type == 'income').id;
  });
  tearDown(() => db.close());

  Future<int> account(String name, {int initial = 0, String type = 'card', String cur = 'KZT'}) =>
      repo.addAccount(name: name, type: type, initialBalance: initial, currency: cur);

  group('Доходы, расходы, баланс', () {
    test('Income, Expense, Cash Flow; начальный баланс учитывается отдельно', () async {
      final a = await account('Kaspi', initial: 100000 * kzt);
      await repo.addTransaction(
          type: 'income', amount: 500000 * kzt, categoryId: incomeCat, accountId: a, date: DateTime.now());
      await repo.addTransaction(
          type: 'expense', amount: 120000 * kzt, categoryId: expenseCat, accountId: a, date: DateTime.now());
      final s = await repo.loadSnapshot();
      final m = s.currentMonth;
      expect(m.income, 500000 * kzt);
      expect(m.expense, 120000 * kzt);
      expect(m.cashFlow, 380000 * kzt);
      expect(s.balances[a], (100000 + 380000) * kzt);
    });

    test('нельзя создать операцию с нулевой суммой', () async {
      final a = await account('A');
      expect(
          () => repo.addTransaction(
              type: 'expense', amount: 0, categoryId: expenseCat, accountId: a, date: DateTime.now()),
          throwsA(isA<DomainException>()));
    });
  });

  group('Переводы между своими счетами', () {
    test('меняют балансы, но не доходы/расходы', () async {
      final a = await account('A', initial: 1000 * kzt);
      final b = await account('B');
      await repo.addTransfer(fromAccountId: a, toAccountId: b, amount: 300 * kzt, date: DateTime.now());
      final s = await repo.loadSnapshot();
      expect(s.balances[a], 700 * kzt);
      expect(s.balances[b], 300 * kzt);
      expect(s.currentMonth.income, 0);
      expect(s.currentMonth.expense, 0);
      expect(s.netWorth.netWorth, 1000 * kzt);
    });

    test('на тот же счёт — запрещено; разные валюты требуют сумму зачисления', () async {
      final a = await account('A', initial: 1000 * kzt);
      final usd = await account('USD', cur: 'USD');
      expect(() => repo.addTransfer(fromAccountId: a, toAccountId: a, amount: 1, date: DateTime.now()),
          throwsA(isA<DomainException>()));
      expect(() => repo.addTransfer(fromAccountId: a, toAccountId: usd, amount: 500 * kzt, date: DateTime.now()),
          throwsA(isA<DomainException>()));
      await repo.addTransfer(
          fromAccountId: a, toAccountId: usd, amount: 500 * kzt, amountTo: 100, date: DateTime.now());
      final s = await repo.loadSnapshot();
      expect(s.balances[usd], 100);
    });
  });

  group('Депозиты', () {
    Future<int> deposit({int initial = 0, int rate = 1200, bool otbasy = false, DateTime? open}) =>
        repo.addDeposit(DepositsCompanion.insert(
          name: 'Деп',
          initialAmount: Value(initial),
          rateBps: Value(rate),
          openDate: open ?? DateTime(2026, 1, 1),
          isOtbasy: Value(otbasy),
          createdAt: DateTime.now(),
        ));

    test('пополнение со счёта — не расход; проценты капитализируются', () async {
      final a = await account('A', initial: 1000000 * kzt);
      final d = await deposit(initial: 0);
      await repo.addDepositOperation(
          depositId: d, type: 'topup', amount: 400000 * kzt, date: DateTime.now(), accountId: a);
      await repo.addInterest(depositId: d, amount: 4000 * kzt, date: DateTime.now(), capitalized: true);
      final s = await repo.loadSnapshot();
      final v = s.deposits.single;
      expect(v.summary.balance, 404000 * kzt);
      expect(s.balances[a], 600000 * kzt);
      expect(s.currentMonth.expense, 0);
      // Капитал не задвоен: 600к на счёте + 404к на депозите.
      expect(s.netWorth.netWorth, 1004000 * kzt);
    });

    test('нельзя снять больше остатка', () async {
      final d = await deposit(initial: 100 * kzt);
      expect(() => repo.addDepositOperation(depositId: d, type: 'withdrawal', amount: 101 * kzt, date: DateTime.now()),
          throwsA(isA<DomainException>()));
    });

    test('месячные проценты и прогноз', () {
      expect(DepositCalc.monthlyInterest(1200000, 1200), 12000); // 12% / 12 = 1%
      final f = DepositCalc.forecast(
          startBalance: 1000000, rateBps: 1200, monthlyTopUp: 100000, capitalization: true,
          from: DateTime(2026, 1), months: 2);
      expect(f[0].balance, 1000000 + 10000 + 100000);
      expect(f[1].balance, 1110000 + 11100 + 100000);
      final noCap = DepositCalc.forecast(
          startBalance: 1000000, rateBps: 1200, monthlyTopUp: 0, capitalization: false,
          from: DateTime(2026, 1), months: 3);
      expect(noCap.last.balance, 1000000);
    });
  });

  group('Отбасы: госпремия', () {
    test('премия = min(взносы, лимит) × процент; условия — из настроек года', () {
      expect(OtbasyCalc.estimateBonus(contributions: 1000000, annualLimit: 2000000, percentBps: 1000), 100000);
      expect(OtbasyCalc.estimateBonus(contributions: 5000000, annualLimit: 2000000, percentBps: 1000), 200000);
      expect(OtbasyCalc.estimateBonus(contributions: 5000000, annualLimit: 2000000, percentBps: 0), 0);
      expect(OtbasyCalc.remainingLimit(1500000, 2000000), 500000);
      expect(OtbasyCalc.remainingLimit(2500000, 2000000), 0);
    });

    test('прогноз не входит в баланс; фактическое начисление — входит', () async {
      final d = await repo.addDeposit(DepositsCompanion.insert(
          name: 'Отбасы', initialAmount: const Value(500000 * kzt), openDate: DateTime(2026, 1, 1),
          isOtbasy: const Value(true), createdAt: DateTime.now()));
      await repo.addDepositOperation(depositId: d, type: 'topup', amount: 100000 * kzt, date: DateTime(2026, 3, 1));
      await repo.addDepositOperation(depositId: d, type: 'topup', amount: 100000 * kzt, date: DateTime(2025, 3, 1));
      await repo.saveGovernmentBonus(depositId: d, year: 2026, percentBps: 1000, annualLimit: 400000 * kzt);
      var s = await repo.loadSnapshot();
      var v = s.deposits.single;
      final bonus = v.bonuses.single;
      // Взносы 2026: 500к (открытие) + 100к = 600к, лимит 400к → 40к.
      expect(bonus.calculatedAmount, 40000 * kzt);
      expect(bonus.actualAmount, isNull);
      expect(v.summary.balance, 700000 * kzt);
      expect(v.summary.governmentBonusActual, 0);

      await repo.saveGovernmentBonus(
          depositId: d, year: 2026, percentBps: 1000, annualLimit: 400000 * kzt, actualAmount: 39000 * kzt);
      s = await repo.loadSnapshot();
      v = s.deposits.single;
      expect(v.bonuses, hasLength(1)); // upsert по (deposit, year), без дубликата
      expect(v.summary.balance, 739000 * kzt);
    });

    test('план до цели', () {
      expect(OtbasyCalc.monthsToGoal(balance: 100, goal: 100, monthlyTopUp: 0, rateBps: 0), 0);
      expect(OtbasyCalc.monthsToGoal(balance: 0, goal: 1000, monthlyTopUp: 100, rateBps: 0), 10);
      expect(OtbasyCalc.monthsToGoal(balance: 0, goal: 1000, monthlyTopUp: 0, rateBps: 0), isNull);
    });
  });

  group('Акции', () {
    test('средняя цена, реализованная и нереализованная прибыль', () async {
      final p = await repo.addPosition(company: 'Kaspi', ticker: 'kspi', currentPrice: 60000 * kzt);
      // 10 шт по 50 000 (+комиссия 1000), 10 шт по 40 000.
      await repo.addTrade(positionId: p, type: 'buy', quantity: 10 * 10000, price: 50000 * kzt, fee: 1000 * kzt, date: DateTime(2026, 1, 1));
      await repo.addTrade(positionId: p, type: 'buy', quantity: 10 * 10000, price: 40000 * kzt, date: DateTime(2026, 2, 1));
      // Продажа 5 шт по 55 000.
      await repo.addTrade(positionId: p, type: 'sell', quantity: 5 * 10000, price: 55000 * kzt, date: DateTime(2026, 3, 1));
      await repo.addDividend(positionId: p, amount: 2000 * kzt, date: DateTime(2026, 4, 1));
      final s = await repo.loadSnapshot();
      final v = s.positions.single;
      expect(v.position.ticker, 'KSPI');
      final sum = v.summary;
      // Себестоимость 20 шт = 901 000; средняя 45 050.
      expect(sum.quantity, 15 * 10000);
      expect(sum.costBasis, 675750 * kzt); // 901000 × 15/20
      expect(sum.averagePrice, 45050 * kzt);
      expect(sum.realizedPnl, (275000 - 225250) * kzt);
      expect(sum.marketValue, 900000 * kzt);
      expect(sum.unrealizedPnl, (900000 - 675750) * kzt);
      expect(sum.dividends, 2000 * kzt);
    });

    test('нельзя продать больше, чем есть (в т.ч. задним числом)', () async {
      final p = await repo.addPosition(company: 'X', ticker: 'X');
      await repo.addTrade(positionId: p, type: 'buy', quantity: 10000, price: 100, date: DateTime(2026, 2, 1));
      expect(() => repo.addTrade(positionId: p, type: 'sell', quantity: 20000, price: 100, date: DateTime(2026, 3, 1)),
          throwsA(isA<DomainException>()));
      expect(() => repo.addTrade(positionId: p, type: 'sell', quantity: 10000, price: 100, date: DateTime(2026, 1, 1)),
          throwsA(isA<DomainException>()));
      // Транзакция откатилась — сделка не сохранилась.
      expect((await repo.loadSnapshot()).positions.single.trades, hasLength(1));
    });

    test('без текущей цены рыночная стоимость неизвестна, а не 0', () async {
      final p = await repo.addPosition(company: 'X', ticker: 'X');
      await repo.addTrade(positionId: p, type: 'buy', quantity: 10000, price: 1000, date: DateTime(2026, 1, 1));
      final v = (await repo.loadSnapshot()).positions.single;
      expect(v.summary.marketValue, isNull);
      expect(v.summary.unrealizedPnl, isNull);
    });

    test('парсинг дробного количества', () {
      expect(InvestmentCalc.parseQty('1,5'), 15000);
      expect(InvestmentCalc.parseQty('0'), isNull);
      expect(InvestmentCalc.formatQty(15000), '1,5');
    });
  });

  group('Кредиты', () {
    test('разбивка регулярного платежа: сначала проценты', () {
      final s = LoanCalc.split(amount: 100000, remaining: 1000000, rateBps: 1200, kind: 'regular');
      expect(s.interest, 10000);
      expect(s.principal, 90000);
      final early = LoanCalc.split(amount: 100000, remaining: 1000000, rateBps: 1200, kind: 'partial');
      expect(early.principal, 100000);
    });

    test('график погашения сходится к нулю; платёж ≤ процентов — пустой график', () {
      final rows = LoanCalc.schedule(
          remaining: 1000000, rateBps: 1200, monthlyPayment: 100000, firstDate: DateTime(2026, 1, 31));
      expect(rows.last.remainingAfter, 0);
      expect(rows.length, 11);
      expect(rows[1].date, DateTime(2026, 2, 28));
      expect(rows.fold<int>(0, (a, r) => a + r.principal), 1000000);
      expect(LoanCalc.schedule(remaining: 1000000, rateBps: 1200, monthlyPayment: 10000, firstDate: DateTime(2026)),
          isEmpty);
    });

    test('платёж со счёта создаёт расход «Кредиты», уменьшает остаток, двигает дату; удаление откатывает', () async {
      final a = await account('A', initial: 500000 * kzt);
      final l = await repo.addLoan(LoansCompanion.insert(
        name: 'Авто', principal: 1000000 * kzt, startBalance: 1000000 * kzt, rateBps: const Value(1200),
        monthlyPayment: 100000 * kzt, startDate: DateTime(2026, 1, 1),
        nextPaymentDate: Value(DateTime(2026, 2, 1)), createdAt: DateTime.now()));
      await repo.payLoan(loanId: l, amount: 100000 * kzt, date: DateTime.now(), kind: 'regular', accountId: a);
      var s = await repo.loadSnapshot();
      var v = s.loans.single;
      expect(v.summary.remaining, 910000 * kzt);
      expect(v.summary.paidInterest, 10000 * kzt);
      expect(v.loan.nextPaymentDate, DateTime(2026, 3, 1));
      expect(s.balances[a], 400000 * kzt);
      expect(s.transactions.single.linkedKind, 'loan_payment');
      expect(() => repo.deleteTransaction(s.transactions.single.id), throwsA(isA<DomainException>()));
      expect(s.netWorth.liabilitiesByGroup['loans'], 910000 * kzt);

      await repo.deleteLoanPayment(v.payments.single.id);
      s = await repo.loadSnapshot();
      v = s.loans.single;
      expect(v.summary.remaining, 1000000 * kzt);
      expect(s.transactions, isEmpty);
      expect(v.loan.nextPaymentDate, DateTime(2026, 2, 1));
    });

    test('досрочное погашение закрывает кредит; недостаточная сумма — ошибка', () async {
      final l = await repo.addLoan(LoansCompanion.insert(
        name: 'К', principal: 1000, startBalance: 1000, monthlyPayment: 100,
        startDate: DateTime(2026), createdAt: DateTime.now()));
      expect(() => repo.payLoan(loanId: l, amount: 500, date: DateTime.now(), kind: 'early'),
          throwsA(isA<DomainException>()));
      await repo.payLoan(loanId: l, amount: 1000, date: DateTime.now(), kind: 'early');
      final v = (await repo.loadSnapshot()).loans.single;
      expect(v.loan.closed, isTrue);
      expect(v.summary.remaining, 0);
    });
  });

  group('Рассрочки', () {
    test('расчёт остатка, оставшихся платежей, просрочки', () {
      final inst = Installment(
        id: 1, name: 'iPhone', totalPrice: 600000, downPayment: 0, months: 6, monthlyPayment: 100000,
        firstPaymentDate: DateTime(2026, 1, 10), closed: false, createdAt: DateTime(2026),
      );
      final pay = InstallmentPayment(id: 1, installmentId: 1, date: DateTime(2026, 1, 10), amount: 100000, kind: 'regular');
      final s = InstallmentCalc.summarize(inst, [pay], today: DateTime(2026, 3, 15));
      expect(s.remaining, 500000);
      expect(s.paymentsMade, 1);
      expect(s.paymentsLeft, 5);
      expect(s.nextDate, DateTime(2026, 2, 10));
      expect(s.overduePayments, 2); // февраль и март не оплачены
      final none = InstallmentCalc.summarize(inst, const [], today: DateTime(2026, 1, 10));
      expect(none.overduePayments, 0); // сегодняшний платёж ещё не просрочен
    });

    test('оплата, переплата запрещена, досрочное закрытие', () async {
      final i = await repo.addInstallment(InstallmentsCompanion.insert(
          name: 'TV', totalPrice: 300000, downPayment: const Value(60000), months: 3,
          monthlyPayment: 80000, firstPaymentDate: DateTime(2026, 1, 1), createdAt: DateTime.now()));
      await repo.payInstallment(installmentId: i, amount: 80000, date: DateTime.now());
      expect(() => repo.payInstallment(installmentId: i, amount: 200000, date: DateTime.now()),
          throwsA(isA<DomainException>()));
      expect(() => repo.payInstallment(installmentId: i, amount: 10, date: DateTime.now(), early: true),
          throwsA(isA<DomainException>()));
      await repo.payInstallment(installmentId: i, amount: 160000, date: DateTime.now(), early: true);
      final v = (await repo.loadSnapshot()).installments.single;
      expect(v.summary.isClosed, isTrue);
      expect(v.installment.closed, isTrue);
    });

    test('взнос не меньше стоимости — ошибка', () {
      expect(
          () => repo.addInstallment(InstallmentsCompanion.insert(
              name: 'X', totalPrice: 100, downPayment: const Value(100), months: 1, monthlyPayment: 1,
              firstPaymentDate: DateTime(2026), createdAt: DateTime.now())),
          throwsA(isA<DomainException>()));
    });
  });

  group('Личные долги', () {
    test('частичные возвраты, статусы, переплата запрещена', () async {
      final a = await account('A', initial: 10000 * kzt);
      final d = await repo.addDebt(
          direction: 'owes_me', personName: 'Ержан', amount: 3000 * kzt, date: DateTime.now(),
          dueDate: DateTime(2099), accountId: a);
      var s = await repo.loadSnapshot();
      expect(s.balances[a], 7000 * kzt); // деньги ушли со счёта
      expect(s.debts.single.summary.status, DebtStatus.open);
      expect(s.netWorth.netWorth, 10000 * kzt); // наличные + дебиторка, без задвоения

      await repo.addDebtPayment(debtId: d, amount: 1000 * kzt, date: DateTime.now(), accountId: a);
      s = await repo.loadSnapshot();
      expect(s.debts.single.summary.status, DebtStatus.partial);
      expect(s.debts.single.summary.remaining, 2000 * kzt);
      expect(s.balances[a], 8000 * kzt);
      expect(() => repo.addDebtPayment(debtId: d, amount: 5000 * kzt, date: DateTime.now()),
          throwsA(isA<DomainException>()));
      await repo.addDebtPayment(debtId: d, amount: 2000 * kzt, date: DateTime.now());
      s = await repo.loadSnapshot();
      expect(s.debts.single.summary.status, DebtStatus.closed);
    });

    test('просрочка и мой долг — обязательство', () async {
      await repo.addDebt(
          direction: 'i_owe', personName: 'Айгуль', amount: 500, date: DateTime(2026), dueDate: DateTime(2020));
      final s = await repo.loadSnapshot();
      expect(s.debts.single.summary.status, DebtStatus.overdue);
      expect(s.netWorth.liabilitiesByGroup['payables'], 500);
      expect(s.netWorth.netWorth, -500);
    });
  });

  group('Net Worth', () {
    test('Assets − Liabilities, каждый объект один раз, без курса — в исключениях', () async {
      final cash = await account('Нал', type: 'cash', initial: 50000 * kzt);
      await account('Kaspi', initial: 200000 * kzt);
      await account('USD', cur: 'USD', initial: 1000);
      await repo.addDeposit(DepositsCompanion.insert(
          name: 'Деп', initialAmount: const Value(300000 * kzt), openDate: DateTime(2026), createdAt: DateTime.now()));
      await repo.addLoan(LoansCompanion.insert(
          name: 'К', principal: 100000 * kzt, startBalance: 100000 * kzt, monthlyPayment: 1,
          startDate: DateTime(2026), createdAt: DateTime.now()));
      await repo.addInstallment(InstallmentsCompanion.insert(
          name: 'И', totalPrice: 40000 * kzt, months: 4, monthlyPayment: 10000 * kzt,
          firstPaymentDate: DateTime(2099), createdAt: DateTime.now()));
      var s = await repo.loadSnapshot();
      final nw = s.netWorth;
      expect(nw.assetsByGroup['cash'], 50000 * kzt);
      expect(nw.assetsByGroup['bank'], 200000 * kzt);
      expect(nw.assetsByGroup['deposits'], 300000 * kzt);
      expect(nw.liabilitiesByGroup['loans'], 100000 * kzt);
      expect(nw.liabilitiesByGroup['installments'], 40000 * kzt);
      expect(nw.netWorth, (550000 - 140000) * kzt);
      expect(nw.excluded.single.currency, 'USD');
      expect(s.balances[cash], 50000 * kzt);

      // После задания курса USD входит в итог.
      await db.into(db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: 'fx_rates', value: '{"USD": 5000000}'));
      s = await repo.loadSnapshot();
      expect(s.netWorth.excluded, isEmpty);
      expect(s.netWorth.assetsByGroup['bank'], 200000 * kzt + 5000 * kzt);
    });

    test('снимок капитала: одна запись на месяц', () async {
      await account('A', initial: 100);
      final s = await repo.loadSnapshot();
      await repo.saveNetWorthSnapshot(s.netWorth, now: DateTime(2026, 5, 1));
      await repo.saveNetWorthSnapshot(s.netWorth, now: DateTime(2026, 5, 20));
      await repo.saveNetWorthSnapshot(s.netWorth, now: DateTime(2026, 6, 1));
      expect(await db.select(db.netWorthSnapshots).get(), hasLength(2));
    });
  });
}
