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
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/icons.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../data/finance_repository.dart';
import '../domain/deposit_calc.dart';
import '../providers/finance_providers.dart';

class DepositsScreen extends ConsumerWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Депозиты',
      actions: [
        IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showDepositForm(context)),
      ],
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            if (s.deposits.isEmpty) {
              return EmptyState(
                icon: CupertinoIcons.lock_shield,
                title: 'Нет депозитов',
                message: 'Добавьте депозит или накопительный счёт Отбасы банка',
                actionLabel: 'Добавить депозит',
                onAction: () => showDepositForm(context),
              );
            }
            var total = 0;
            for (final d in s.deposits.where((d) => !d.deposit.closed)) {
              total += s.converter.toKzt(d.summary.balance, d.deposit.currency) ?? 0;
            }
            final p = AppPalette.of(context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  gradient: true,
                  child: MetricTile(label: 'Всего на депозитах', value: Money.format(total), large: true),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final d in s.deposits) ...[
                  AppCard(
                    onTap: () => context.go('/finance/deposits/${d.deposit.id}'),
                    child: Row(children: [
                      IconBubble(d.deposit.isOtbasy ? CupertinoIcons.house_fill : CupertinoIcons.lock_shield_fill),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(d.deposit.name, style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            [d.deposit.bank, Rate.format(d.deposit.rateBps), if (d.deposit.closed) 'закрыт']
                                .whereType<String>()
                                .join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(Money.format(d.summary.balance, currency: d.deposit.currency),
                            style: Theme.of(context).textTheme.titleSmall),
                        Text('+${Money.format(d.summary.totalInterest, currency: d.deposit.currency)}',
                            style: TextStyle(color: p.positive, fontSize: 12)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

Future<void> showDepositForm(BuildContext context, {Deposit? deposit, bool otbasy = false}) =>
    showFormSheet(context,
        title: deposit == null ? 'Новый депозит' : 'Редактировать депозит',
        builder: (_) => _DepositForm(deposit: deposit, otbasy: otbasy));

class _DepositForm extends ConsumerStatefulWidget {
  const _DepositForm({this.deposit, this.otbasy = false});
  final Deposit? deposit;
  final bool otbasy;
  @override
  ConsumerState<_DepositForm> createState() => _DepositFormState();
}

class _DepositFormState extends ConsumerState<_DepositForm> {
  final _form = GlobalKey<FormState>();
  late final d = widget.deposit;
  late final _name = TextEditingController(text: d?.name);
  late final _bank = TextEditingController(text: d?.bank ?? (widget.otbasy ? 'Отбасы банк' : null));
  late final _initial = TextEditingController(text: d == null ? '' : Money.toInput(d!.initialAmount));
  late final _rate = TextEditingController(text: d == null ? '' : Rate.toInput(d!.rateBps));
  late final _monthly = TextEditingController(text: d == null || d!.monthlyTopUp == 0 ? '' : Money.toInput(d!.monthlyTopUp));
  late final _topUpDay = TextEditingController(text: d?.topUpDay?.toString());
  late final _goalTitle = TextEditingController(text: d?.goalTitle);
  late final _goalAmount = TextEditingController(text: d?.goalAmount == null ? '' : Money.toInput(d!.goalAmount!));
  late String _currency = d?.currency ?? 'KZT';
  late DateTime _open = d?.openDate ?? Dates.today();
  late DateTime? _end = d?.endDate;
  late bool _cap = d?.capitalization ?? true;
  late bool _otbasy = d?.isOtbasy ?? widget.otbasy;
  late bool _closed = d?.closed ?? false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Отбасы банк (жилищные накопления)'),
          value: _otbasy,
          onChanged: (v) => setState(() {
            _otbasy = v;
            if (v && _bank.text.isEmpty) _bank.text = 'Отбасы банк';
          }),
        ),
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
        MoneyField(controller: _initial, label: 'Сумма при открытии', currency: _currency, required: false, allowZero: true),
        formGap,
        NumberField(
            controller: _rate,
            label: _otbasy ? 'Ставка вознаграждения банка, % годовых' : 'Ставка, % годовых',
            suffix: '%',
            validator: (v) => v == null || v.isEmpty || Rate.parse(v) != null ? null : 'Некорректная ставка'),
        formGap,
        DateField(label: 'Дата открытия', value: _open, onChanged: (v) => setState(() => _open = v ?? _open)),
        formGap,
        DateField(label: 'Дата окончания', value: _end, clearable: true, onChanged: (v) => setState(() => _end = v)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Капитализация процентов'),
          value: _cap,
          onChanged: (v) => setState(() => _cap = v),
        ),
        MoneyField(controller: _monthly, label: 'Плановое ежемесячное пополнение', currency: _currency, required: false, allowZero: true),
        formGap,
        NumberField(
            controller: _topUpDay,
            label: 'День пополнения (1–31)',
            decimal: false,
            validator: (v) {
              if (v == null || v.isEmpty) return null;
              final n = int.tryParse(v);
              return n == null || n < 1 || n > 31 ? 'От 1 до 31' : null;
            }),
        if (_otbasy) ...[
          formGap,
          TextFormField(controller: _goalTitle, decoration: const InputDecoration(labelText: 'Цель (например, квартира)')),
          formGap,
          MoneyField(controller: _goalAmount, label: 'Целевая сумма накоплений', required: false, allowZero: true),
        ],
        if (d != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Депозит закрыт'),
            value: _closed,
            onChanged: (v) => setState(() => _closed = v),
          ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(financeRepositoryProvider);
    final rate = Rate.parse(_rate.text) ?? 0;
    final monthly = Money.parse(_monthly.text) ?? 0;
    final day = int.tryParse(_topUpDay.text);
    final goal = Money.parse(_goalAmount.text);
    String? c(TextEditingController t) => t.text.trim().isEmpty ? null : t.text.trim();
    final ok = await runGuarded(context, () async {
      if (d == null) {
        await repo.addDeposit(DepositsCompanion.insert(
          name: _name.text.trim(),
          bank: Value(c(_bank)),
          currency: Value(_currency),
          initialAmount: Value(Money.parse(_initial.text) ?? 0),
          rateBps: Value(rate),
          openDate: _open,
          endDate: Value(_end),
          capitalization: Value(_cap),
          monthlyTopUp: Value(monthly),
          topUpDay: Value(day),
          isOtbasy: Value(_otbasy),
          goalTitle: Value(_otbasy ? c(_goalTitle) : null),
          goalAmount: Value(_otbasy && goal != null && goal > 0 ? goal : null),
          createdAt: DateTime.now(),
        ));
      } else {
        await repo.updateDeposit(d!.copyWith(
          name: _name.text.trim(),
          bank: Value(c(_bank)),
          currency: _currency,
          initialAmount: Money.parse(_initial.text) ?? 0,
          rateBps: rate,
          openDate: _open,
          endDate: Value(_end),
          capitalization: _cap,
          monthlyTopUp: monthly,
          topUpDay: Value(day),
          isOtbasy: _otbasy,
          goalTitle: Value(_otbasy ? c(_goalTitle) : null),
          goalAmount: Value(_otbasy && goal != null && goal > 0 ? goal : null),
          closed: _closed,
        ));
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

class DepositDetailScreen extends ConsumerStatefulWidget {
  const DepositDetailScreen({super.key, required this.depositId});
  final int depositId;
  @override
  ConsumerState<DepositDetailScreen> createState() => _DepositDetailScreenState();
}

class _DepositDetailScreenState extends ConsumerState<DepositDetailScreen> {
  int _horizon = 12;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final s = ref.watch(financeSnapshotProvider).value;
    final v = s?.deposits.where((x) => x.deposit.id == widget.depositId).firstOrNull;
    if (s == null || v == null) return const PageScaffold(title: 'Депозит', children: []);
    final d = v.deposit;
    final cur = d.currency;
    String m(int x) => Money.format(x, currency: cur);
    final repo = ref.read(financeRepositoryProvider);
    final forecast = DepositCalc.forecast(
      startBalance: v.summary.balance,
      rateBps: d.rateBps,
      monthlyTopUp: d.monthlyTopUp,
      capitalization: d.capitalization,
      from: DateTime.now(),
      months: _horizon,
    );

    // Единая история операций депозита.
    final history = <(DateTime, String, int, VoidCallback)>[
      for (final o in v.operations)
        (o.date, o.type == 'topup' ? 'Пополнение' : 'Снятие', o.type == 'topup' ? o.amount : -o.amount,
            () => _confirm('операцию', () => repo.deleteDepositOperation(o.id))),
      for (final i in v.interest)
        (i.date, i.capitalized ? 'Вознаграждение (капитализация)' : 'Вознаграждение (выплата)', i.amount,
            () => _confirm('начисление', () => repo.deleteInterest(i.id))),
      for (final b in v.bonuses.where((b) => b.actualAmount != null))
        (b.accruedDate ?? DateTime(b.year, 12, 31), 'Госпремия за ${b.year}', b.actualAmount!, () {}),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    return PageScaffold(
      title: d.name,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'edit') showDepositForm(context, deposit: d);
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: 'Удалить депозит?', message: 'Вся история операций и начислений будет удалена.');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deleteDeposit(d.id));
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
            MetricTile(label: [d.bank, Rate.format(d.rateBps)].whereType<String>().join(' · '), value: m(v.summary.balance), large: true),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: MetricTile(label: 'Внесено', value: m(v.summary.contributed - v.summary.withdrawn))),
              Expanded(child: MetricTile(label: 'Вознаграждение банка', value: m(v.summary.totalInterest), valueColor: p.positive)),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(
                  child: MetricTile(
                      label: 'Доходность',
                      value: v.summary.yieldRatio == null ? '—' : '${(v.summary.yieldRatio! * 100).toStringAsFixed(2)}%')),
              Expanded(
                  child: MetricTile(
                      label: 'Окончание', value: d.endDate == null ? 'Бессрочный' : Dates.numeric(d.endDate!))),
            ]),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(
              child: OutlinedButton(
                  onPressed: () => _operation(s, d, 'topup'), child: const Text('Пополнить'))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: OutlinedButton(
                  onPressed: () => _operation(s, d, 'withdrawal'), child: const Text('Снять'))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: OutlinedButton(onPressed: () => _interest(s, d), child: const Text('Проценты'))),
        ]),
        if (d.isOtbasy) _OtbasySection(view: v),
        const SectionHeader('Прогноз накоплений'),
        AppCard(
          child: Column(children: [
            Segmented<int>(
              value: _horizon,
              items: const {12: '1 год', 24: '2 года', 60: '5 лет'},
              onChanged: (x) => setState(() => _horizon = x),
            ),
            const SizedBox(height: AppSpacing.md),
            TimeLineChart(
              points: [
                SeriesPoint(DateTime.now(), v.summary.balance / Money.scale),
                for (final f in forecast) SeriesPoint(f.date, f.balance / Money.scale),
              ],
              format: (x) => x >= 1000000 ? '${(x / 1000000).toStringAsFixed(1)}м' : '${(x / 1000).round()}к',
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Через $_horizon мес.: ${m(forecast.isEmpty ? v.summary.balance : forecast.last.balance)}. '
              'Оценка по текущей ставке и плановому пополнению ${m(d.monthlyTopUp)}; '
              'госпремия в прогноз не включена.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ]),
        ),
        const SectionHeader('История операций'),
        if (history.isEmpty)
          const EmptyState(icon: CupertinoIcons.clock, title: 'Операций пока нет')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final h in history)
                ListRow(
                  title: h.$2,
                  subtitle: Dates.numeric(h.$1),
                  trailing: Money.format(h.$3, currency: cur, showSign: true),
                  trailingColor: h.$3 >= 0 ? p.positive : p.text,
                  onTap: h.$4,
                ),
            ]),
          ),
      ],
    );
  }

  Future<void> _confirm(String what, Future<void> Function() action) async {
    final ok = await confirmDelete(context, title: 'Удалить $what?');
    if (ok && mounted) await runGuarded(context, action);
  }

  Future<void> _operation(FinanceSnapshot s, Deposit d, String type) async {
    final amount = TextEditingController();
    final comment = TextEditingController();
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: type == 'topup' ? 'Пополнение' : 'Снятие',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  MoneyField(controller: amount, currency: d.currency, autofocus: true),
                  formGap,
                  SelectField<int?>(
                    label: type == 'topup' ? 'Со счёта' : 'На счёт',
                    value: accountId,
                    items: {
                      null: 'Не связывать со счётом',
                      for (final a in s.accounts.where((a) => !a.archived && a.currency == d.currency)) a.id: a.name,
                    },
                    onChanged: (x) => set(() => accountId = x),
                  ),
                  const SizedBox(height: 4),
                  Text('Перемещение между своими счетами — не доход и не расход.',
                      style: Theme.of(ctx).textTheme.bodySmall),
                  formGap,
                  DateField(label: 'Дата', value: date, onChanged: (x) => set(() => date = x ?? date)),
                  formGap,
                  TextFormField(controller: comment, decoration: const InputDecoration(labelText: 'Комментарий')),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      final ok = await runGuarded(
                          ctx,
                          () => ref.read(financeRepositoryProvider).addDepositOperation(
                              depositId: d.id,
                              type: type,
                              amount: Money.parse(amount.text)!,
                              date: date,
                              accountId: accountId,
                              comment: comment.text));
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'),
                  ),
                ]),
              ),
            ));
  }

  Future<void> _interest(FinanceSnapshot s, Deposit d) async {
    final amount = TextEditingController();
    var capitalized = d.capitalization;
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Начисленные проценты',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  MoneyField(controller: amount, currency: d.currency, autofocus: true),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Капитализировано (осталось на депозите)'),
                    value: capitalized,
                    onChanged: (x) => set(() => capitalized = x),
                  ),
                  if (!capitalized)
                    SelectField<int?>(
                      label: 'Выплачено на счёт',
                      value: accountId,
                      items: {
                        null: 'Не связывать',
                        for (final a in s.accounts.where((a) => !a.archived && a.currency == d.currency)) a.id: a.name,
                      },
                      onChanged: (x) => set(() => accountId = x),
                    ),
                  formGap,
                  DateField(label: 'Дата', value: date, onChanged: (x) => set(() => date = x ?? date)),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      final ok = await runGuarded(
                          ctx,
                          () => ref.read(financeRepositoryProvider).addInterest(
                              depositId: d.id,
                              amount: Money.parse(amount.text)!,
                              date: date,
                              capitalized: capitalized,
                              payoutAccountId: accountId));
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'),
                  ),
                ]),
              ),
            ));
  }
}

/// Расширенная карточка Отбасы банка: цель, план, вознаграждение, госпремия.
class _OtbasySection extends ConsumerWidget {
  const _OtbasySection({required this.view});
  final DepositView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final d = view.deposit;
    final year = DateTime.now().year;
    final contributions = OtbasyCalc.contributionsInYear(d, view.operations, year);
    final current = view.bonuses.where((b) => b.year == year).firstOrNull;
    final projected = current == null
        ? null
        : OtbasyCalc.estimateBonus(
            contributions: contributions, annualLimit: current.annualLimit, percentBps: current.percentBps);
    final goal = d.goalAmount;
    final monthsPlain = goal == null
        ? null
        : OtbasyCalc.monthsToGoal(
            balance: view.summary.balance, goal: goal, monthlyTopUp: d.monthlyTopUp, rateBps: d.rateBps);
    final monthsWithBonus = goal == null || current == null
        ? null
        : OtbasyCalc.monthsToGoal(
            balance: view.summary.balance,
            goal: goal,
            monthlyTopUp: d.monthlyTopUp,
            rateBps: d.rateBps,
            projectedAnnualBonus: OtbasyCalc.estimateBonus(
                contributions: d.monthlyTopUp * 12,
                annualLimit: current.annualLimit,
                percentBps: current.percentBps),
            includeProjectedBonus: true);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader('Отбасы банк · цель'),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (goal == null)
            Text('Укажите целевую сумму в настройках депозита, чтобы видеть план.', style: t.bodySmall)
          else ...[
            Text(d.goalTitle ?? 'Цель накоплений', style: t.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            ProgressBar(view.summary.balance / goal),
            const SizedBox(height: 6),
            Text('${Money.format(view.summary.balance)} из ${Money.format(goal)} · '
                '${(view.summary.balance * 100 / goal).clamp(0, 100).round()}%', style: t.bodySmall),
            const SizedBox(height: AppSpacing.md),
            MetricTile(
              label: 'План при пополнении ${Money.format(d.monthlyTopUp)}/мес',
              value: monthsPlain == null
                  ? (d.monthlyTopUp == 0 ? 'Задайте ежемесячное пополнение' : 'Более 50 лет')
                  : (monthsPlain == 0 ? 'Цель достигнута' : '≈ $monthsPlain мес. (${Dates.month(Dates.addMonths(DateTime.now(), monthsPlain))})'),
              caption: monthsWithBonus == null || monthsWithBonus == monthsPlain
                  ? 'Без учёта госпремии'
                  : 'С прогнозной премией ≈ $monthsWithBonus мес. (не гарантировано)',
            ),
          ],
        ]),
      ),
      SectionHeader('Государственная премия',
          action: 'Условия $year', onAction: () => _editBonus(context, ref, year, current)),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: MetricTile(label: 'Взносы в $year', value: Money.format(contributions))),
            Expanded(
                child: MetricTile(
                    label: 'Остаток лимита',
                    value: current == null ? '—' : Money.format(OtbasyCalc.remainingLimit(contributions, current.annualLimit)))),
          ]),
          const SizedBox(height: AppSpacing.md),
          Row(children: [
            Expanded(
              child: MetricTile(
                label: 'Предварительный расчёт',
                value: projected == null ? 'Условия не заданы' : Money.format(projected),
                caption: 'прогноз, не получено',
                captionColor: p.warning,
              ),
            ),
            Expanded(
              child: MetricTile(
                label: 'Фактически начислено',
                value: current?.actualAmount == null ? 'Ещё нет' : Money.format(current!.actualAmount!),
                valueColor: current?.actualAmount == null ? p.textSecondary : p.positive,
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Процент и годовой лимит премии меняются государством — задайте их вручную '
            'на каждый год. В баланс входит только фактически начисленная сумма.',
            style: t.bodySmall,
          ),
        ]),
      ),
      if (view.bonuses.isNotEmpty) ...[
        const SectionHeader('История начислений премии'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
          child: Column(children: [
            for (final b in view.bonuses)
              ListRow(
                title: '${b.year} год · ${Rate.format(b.percentBps)}, лимит ${Money.format(b.annualLimit)}',
                subtitle: 'Расчёт: ${Money.format(b.calculatedAmount)}',
                trailing: b.actualAmount == null ? 'не начислено' : Money.format(b.actualAmount!),
                trailingColor: b.actualAmount == null ? p.textSecondary : p.positive,
                onTap: () => _editBonus(context, ref, b.year, b),
              ),
          ]),
        ),
      ],
    ]);
  }

  Future<void> _editBonus(BuildContext context, WidgetRef ref, int defaultYear, GovernmentBonus? b) async {
    final year = TextEditingController(text: (b?.year ?? defaultYear).toString());
    final percent = TextEditingController(text: b == null ? '' : Rate.toInput(b.percentBps));
    final limit = TextEditingController(text: b == null ? '' : Money.toInput(b.annualLimit));
    final actual = TextEditingController(text: b?.actualAmount == null ? '' : Money.toInput(b!.actualAmount!));
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Условия госпремии',
        builder: (ctx) => Form(
              key: form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                NumberField(
                    controller: year,
                    label: 'Год начисления',
                    decimal: false,
                    validator: (v) => int.tryParse(v ?? '') == null ? 'Укажите год' : null),
                formGap,
                NumberField(
                    controller: percent,
                    label: 'Процент премии',
                    suffix: '%',
                    validator: (v) => Rate.parse(v) == null ? 'Укажите процент' : null),
                formGap,
                MoneyField(controller: limit, label: 'Годовой лимит взносов для премии'),
                formGap,
                MoneyField(
                    controller: actual,
                    label: 'Фактически начисленная сумма',
                    required: false,
                    allowZero: true),
                const SizedBox(height: 4),
                Text('Оставьте пустым, пока премия не начислена банком.',
                    style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () async {
                    if (!form.currentState!.validate()) return;
                    final act = Money.parse(actual.text);
                    final ok = await runGuarded(
                        ctx,
                        () => ref.read(financeRepositoryProvider).saveGovernmentBonus(
                              depositId: view.deposit.id,
                              year: int.parse(year.text),
                              percentBps: Rate.parse(percent.text)!,
                              annualLimit: Money.parse(limit.text)!,
                              actualAmount: act == null || act == 0 ? null : act,
                            ));
                    if (ok && ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
                if (b != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () async {
                      await ref.read(financeRepositoryProvider).deleteGovernmentBonus(b.id);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text('Удалить запись', style: TextStyle(color: AppPalette.of(ctx).error)),
                  ),
                ],
              ]),
            ));
  }
}
