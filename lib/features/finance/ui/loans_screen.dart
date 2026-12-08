import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/icons.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../data/finance_repository.dart';
import '../domain/credit_calc.dart';
import '../providers/finance_providers.dart';

class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Кредиты',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showLoanForm(context))],
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            final p = AppPalette.of(context);
            if (s.loans.isEmpty) {
              return EmptyState(
                  icon: CupertinoIcons.money_dollar_circle,
                  title: 'Кредитов нет',
                  actionLabel: 'Добавить кредит',
                  onAction: () => showLoanForm(context));
            }
            final active = s.loans.where((l) => !l.loan.closed).toList();
            var remaining = 0, monthly = 0;
            for (final l in active) {
              remaining += s.converter.toKzt(l.summary.remaining, l.loan.currency) ?? 0;
              monthly += s.converter.toKzt(l.loan.monthlyPayment, l.loan.currency) ?? 0;
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                gradient: true,
                child: Row(children: [
                  Expanded(child: MetricTile(label: 'Остаток долга', value: Money.format(remaining), large: true)),
                  Expanded(child: MetricTile(label: 'Платежи в месяц', value: Money.format(monthly))),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final l in s.loans) ...[
                AppCard(
                  onTap: () => context.go('/finance/loans/${l.loan.id}'),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(l.loan.name, style: Theme.of(context).textTheme.titleSmall)),
                      if (l.loan.closed)
                        const StatusBadge('Погашен')
                      else if (l.overdue)
                        StatusBadge('Просрочен', color: p.error)
                      else if (l.loan.nextPaymentDate != null)
                        StatusBadge('Платёж ${Dates.relative(l.loan.nextPaymentDate!)}', color: p.info),
                    ]),
                    const SizedBox(height: AppSpacing.sm),
                    ProgressBar(l.loan.startBalance == 0 ? 1 : 1 - l.summary.remaining / l.loan.startBalance),
                    const SizedBox(height: 6),
                    Text(
                        'Осталось ${Money.format(l.summary.remaining, currency: l.loan.currency)} из '
                        '${Money.format(l.loan.startBalance, currency: l.loan.currency)}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ]);
          },
        ),
      ],
    );
  }
}

Future<void> showLoanForm(BuildContext context, {Loan? loan}) => showFormSheet(context,
    title: loan == null ? 'Новый кредит' : 'Редактировать кредит', builder: (_) => _LoanForm(loan: loan));

class _LoanForm extends ConsumerStatefulWidget {
  const _LoanForm({this.loan});
  final Loan? loan;
  @override
  ConsumerState<_LoanForm> createState() => _LoanFormState();
}

class _LoanFormState extends ConsumerState<_LoanForm> {
  final _form = GlobalKey<FormState>();
  late final l = widget.loan;
  late final _name = TextEditingController(text: l?.name);
  late final _bank = TextEditingController(text: l?.bank);
  late final _principal = TextEditingController(text: l == null ? '' : Money.toInput(l!.principal));
  late final _start = TextEditingController(text: l == null ? '' : Money.toInput(l!.startBalance));
  late final _rate = TextEditingController(text: l == null ? '' : Rate.toInput(l!.rateBps));
  late final _monthly = TextEditingController(text: l == null ? '' : Money.toInput(l!.monthlyPayment));
  late DateTime _startDate = l?.startDate ?? Dates.today();
  late DateTime? _endDate = l?.endDate;
  late DateTime? _next = l?.nextPaymentDate ?? Dates.addMonths(Dates.today(), 1);
  late String _currency = l?.currency ?? 'KZT';

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Введите название' : null),
        formGap,
        SuggestField(controller: _bank, label: 'Банк', suggestions: AppIcons.defaultBanks),
        formGap,
        SelectField<String>(
            label: 'Валюта',
            value: _currency,
            items: {for (final c in Money.supportedCurrencies) c: c},
            onChanged: (v) => setState(() => _currency = v ?? 'KZT')),
        formGap,
        MoneyField(controller: _principal, label: 'Первоначальная сумма', currency: _currency),
        formGap,
        MoneyField(controller: _start, label: 'Текущий остаток долга', currency: _currency),
        const SizedBox(height: 4),
        Text('Если кредит новый — равен первоначальной сумме.', style: Theme.of(context).textTheme.bodySmall),
        formGap,
        NumberField(
            controller: _rate,
            label: 'Процентная ставка, % годовых',
            suffix: '%',
            validator: (v) => v == null || v.isEmpty || Rate.parse(v) != null ? null : 'Некорректная ставка'),
        formGap,
        MoneyField(controller: _monthly, label: 'Ежемесячный платёж', currency: _currency),
        formGap,
        DateField(label: 'Дата начала', value: _startDate, onChanged: (v) => setState(() => _startDate = v ?? _startDate)),
        formGap,
        DateField(label: 'Дата окончания', value: _endDate, clearable: true, onChanged: (v) => setState(() => _endDate = v)),
        formGap,
        DateField(label: 'Следующая дата платежа', value: _next, clearable: true, onChanged: (v) => setState(() => _next = v)),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(financeRepositoryProvider);
    final bank = _bank.text.trim().isEmpty ? null : _bank.text.trim();
    final ok = await runGuarded(context, () async {
      if (l == null) {
        await repo.addLoan(LoansCompanion.insert(
          name: _name.text.trim(),
          bank: Value(bank),
          currency: Value(_currency),
          principal: Money.parse(_principal.text)!,
          startBalance: Money.parse(_start.text)!,
          rateBps: Value(Rate.parse(_rate.text) ?? 0),
          monthlyPayment: Money.parse(_monthly.text)!,
          startDate: _startDate,
          endDate: Value(_endDate),
          nextPaymentDate: Value(_next),
          createdAt: DateTime.now(),
        ));
      } else {
        await repo.updateLoan(l!.copyWith(
          name: _name.text.trim(),
          bank: Value(bank),
          currency: _currency,
          principal: Money.parse(_principal.text)!,
          startBalance: Money.parse(_start.text)!,
          rateBps: Rate.parse(_rate.text) ?? 0,
          monthlyPayment: Money.parse(_monthly.text)!,
          startDate: _startDate,
          endDate: Value(_endDate),
          nextPaymentDate: Value(_next),
        ));
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

class LoanDetailScreen extends ConsumerStatefulWidget {
  const LoanDetailScreen({super.key, required this.loanId});
  final int loanId;
  @override
  ConsumerState<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends ConsumerState<LoanDetailScreen> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final s = ref.watch(financeSnapshotProvider).value;
    final v = s?.loans.where((x) => x.loan.id == widget.loanId).firstOrNull;
    if (s == null || v == null) return const PageScaffold(title: 'Кредит', children: []);
    final loan = v.loan;
    final sum = v.summary;
    String m(int x) => Money.format(x, currency: loan.currency);
    final repo = ref.read(financeRepositoryProvider);
    final schedule = loan.closed || loan.nextPaymentDate == null
        ? const <LoanScheduleRow>[]
        : LoanCalc.schedule(
            remaining: sum.remaining,
            rateBps: loan.rateBps,
            monthlyPayment: loan.monthlyPayment,
            firstDate: loan.nextPaymentDate!);
    final futureInterest = schedule.fold<int>(0, (a, r) => a + r.interest);

    return PageScaffold(
      title: loan.name,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'edit') showLoanForm(context, loan: loan);
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: 'Удалить кредит?',
                  message: 'История платежей и связанные расходы тоже будут удалены.');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deleteLoan(loan.id));
                if (context.mounted) context.pop();
              }
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Редактировать')),
            PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
      ],
      children: [
        AppCard(
          gradient: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            MetricTile(
                label: [loan.bank, Rate.format(loan.rateBps)].whereType<String>().join(' · '),
                value: m(sum.remaining),
                caption: 'остаток долга',
                large: true),
            const SizedBox(height: AppSpacing.md),
            ProgressBar(loan.startBalance == 0 ? 1 : 1 - sum.remaining / loan.startBalance),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: MetricTile(label: 'Платёж', value: m(loan.monthlyPayment))),
              Expanded(
                  child: MetricTile(
                      label: 'Следующий',
                      value: loan.closed
                          ? 'Погашен'
                          : (loan.nextPaymentDate == null ? '—' : Dates.numeric(loan.nextPaymentDate!)),
                      valueColor: v.overdue ? p.error : null)),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Выплачено всего', value: m(sum.paidTotal))),
              Expanded(child: MetricTile(label: 'Из них проценты', value: m(sum.paidInterest))),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Основной долг погашен', value: m(sum.paidPrincipal))),
              Expanded(
                  child: MetricTile(
                      label: 'Проценты впереди (оценка)',
                      value: schedule.isEmpty ? '—' : m(futureInterest))),
            ]),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!loan.closed)
          Row(children: [
            Expanded(child: FilledButton(onPressed: () => _pay(s, v, 'regular'), child: const Text('Платёж'))),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: OutlinedButton(onPressed: () => _pay(s, v, 'partial'), child: const Text('Частично'))),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: OutlinedButton(onPressed: () => _pay(s, v, 'early'), child: const Text('Досрочно'))),
          ]),
        if (schedule.isNotEmpty || (!loan.closed && loan.nextPaymentDate != null)) ...[
          const SectionHeader('График платежей'),
          if (schedule.isEmpty)
            AppCard(
                child: Text('Платёж не покрывает проценты — долг не будет погашен. Проверьте сумму платежа.',
                    style: TextStyle(color: p.error)))
          else
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
              child: Column(children: [
                for (final r in (_showAll ? schedule : schedule.take(6)))
                  ListRow(
                    title: Dates.numeric(r.date),
                    subtitle: 'Основной долг ${m(r.principal)} · проценты ${m(r.interest)}',
                    trailing: m(r.payment),
                    trailingSub: 'остаток ${m(r.remainingAfter)}',
                  ),
                if (schedule.length > 6)
                  TextButton(
                    onPressed: () => setState(() => _showAll = !_showAll),
                    child: Text(_showAll ? 'Свернуть' : 'Показать все ${schedule.length}'),
                  ),
              ]),
            ),
        ],
        const SectionHeader('История платежей'),
        if (v.payments.isEmpty)
          const EmptyState(icon: CupertinoIcons.clock, title: 'Платежей пока нет')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final pay in v.payments)
                ListRow(
                  title: '${Dates.numeric(pay.date)} · ${_kind(pay.kind)}',
                  subtitle: 'Долг ${m(pay.principalPart)} · проценты ${m(pay.interestPart)}'
                      '${pay.transactionId != null ? ' · списано со счёта' : ''}',
                  trailing: m(pay.amount),
                  onTap: () async {
                    final ok = await confirmDelete(context,
                        title: 'Удалить платёж?', message: 'Связанный расход тоже будет удалён.');
                    if (ok && context.mounted) {
                      await runGuarded(context, () => repo.deleteLoanPayment(pay.id));
                    }
                  },
                ),
            ]),
          ),
      ],
    );
  }

  static String _kind(String k) =>
      switch (k) { 'regular' => 'по графику', 'partial' => 'частичное досрочное', _ => 'полное досрочное' };

  Future<void> _pay(FinanceSnapshot s, LoanView v, String kind) async {
    final loan = v.loan;
    final amount = TextEditingController(
        text: Money.toInput(kind == 'early'
            ? v.summary.remaining
            : (kind == 'regular'
                ? (v.summary.remaining + LoanCalc.monthlyInterest(v.summary.remaining, loan.rateBps) <
                        loan.monthlyPayment
                    ? v.summary.remaining + LoanCalc.monthlyInterest(v.summary.remaining, loan.rateBps)
                    : loan.monthlyPayment)
                : 0)));
    if (kind == 'partial') amount.clear();
    final principal = TextEditingController();
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: switch (kind) {
          'regular' => 'Платёж по графику',
          'partial' => 'Частичное досрочное погашение',
          _ => 'Полное досрочное погашение',
        },
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) {
                final a = Money.parse(amount.text) ?? 0;
                final split = LoanCalc.split(
                    amount: a, remaining: v.summary.remaining, rateBps: loan.rateBps, kind: kind);
                return Form(
                  key: form,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    TextFormField(
                      controller: amount,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Сумма', suffixText: Money.symbol(loan.currency)),
                      onChanged: (_) => set(() {}),
                      validator: (x) => (Money.parse(x) ?? 0) <= 0 ? 'Введите сумму' : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                        'Основной долг: ${Money.format(split.principal, currency: loan.currency)} · '
                        'проценты: ${Money.format(split.interest, currency: loan.currency)}',
                        style: Theme.of(ctx).textTheme.bodySmall),
                    if (kind == 'regular') ...[
                      formGap,
                      MoneyField(
                          controller: principal,
                          label: 'Доля основного долга по выписке банка (необязательно)',
                          currency: loan.currency,
                          required: false,
                          allowZero: true),
                    ],
                    formGap,
                    SelectField<int?>(
                      label: 'Списать со счёта',
                      value: accountId,
                      items: {
                        null: 'Не списывать (учёт только в кредите)',
                        for (final acc in s.accounts.where((x) => !x.archived && x.currency == loan.currency))
                          acc.id: acc.name,
                      },
                      onChanged: (x) => set(() => accountId = x),
                    ),
                    const SizedBox(height: 4),
                    Text('Со счётом платёж попадёт в расходы категории «Кредиты».',
                        style: Theme.of(ctx).textTheme.bodySmall),
                    formGap,
                    DateField(label: 'Дата', value: date, onChanged: (x) => set(() => date = x ?? date)),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: () async {
                        if (!form.currentState!.validate()) return;
                        final pr = Money.parse(principal.text);
                        final ok = await runGuarded(
                            ctx,
                            () => ref.read(financeRepositoryProvider).payLoan(
                                loanId: loan.id,
                                amount: Money.parse(amount.text)!,
                                date: date,
                                kind: kind,
                                accountId: accountId,
                                principalOverride: pr == null || pr == 0 ? null : pr));
                        if (ok && ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Оплатить'),
                    ),
                  ]),
                );
              },
            ));
  }
}
