import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../domain/ledger.dart';
import '../providers/finance_providers.dart';
import 'finance_forms.dart';

/// Переключатель месяца ‹ Декабрь 2026 ›.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({super.key, required this.month, required this.onChanged});
  final DateTime? month;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final m = month;
    return Row(
      children: [
        IconButton(
          icon: const Icon(CupertinoIcons.chevron_left, size: 18),
          onPressed: () => onChanged(DateTime((m ?? DateTime.now()).year, (m ?? DateTime.now()).month - 1)),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(m == null ? Dates.monthStart(DateTime.now()) : null),
            child: Text(m == null ? 'Весь период' : Dates.month(m),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(color: p.text)),
          ),
        ),
        IconButton(
          icon: const Icon(CupertinoIcons.chevron_right, size: 18),
          onPressed: () => onChanged(DateTime((m ?? DateTime.now()).year, (m ?? DateTime.now()).month + 1)),
        ),
      ],
    );
  }
}

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key, this.initialType});
  final String? initialType;
  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  late String _type = widget.initialType ?? 'all';
  int? _categoryId;
  int? _accountId;
  DateTime? _month = Dates.monthStart(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Доходы и расходы',
      actions: [
        IconButton(
            icon: const Icon(CupertinoIcons.add),
            onPressed: () => showTransactionForm(context, type: _type == 'income' ? 'income' : 'expense')),
      ],
      children: [
        AsyncView<FinanceSnapshot>(value: snap, builder: _body),
      ],
    );
  }

  Widget _body(FinanceSnapshot s) {
    final p = AppPalette.of(context);
    final q = _search.text.trim().toLowerCase();
    final list = s.transactions.where((t) {
      if (_type != 'all' && t.type != _type) return false;
      if (_categoryId != null && t.categoryId != _categoryId) return false;
      if (_accountId != null && t.accountId != _accountId) return false;
      if (_month != null &&
          (t.date.isBefore(_month!) || !t.date.isBefore(Dates.nextMonthStart(_month!)))) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${s.category(t.categoryId)?.name ?? ''} ${t.comment ?? ''} '
                '${s.account(t.accountId)?.name ?? ''} ${Money.toInput(t.amount)}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
    final sum = FinanceCalc.cashFlow(list, toKzt: s.txToKzt);

    // Группировка по дням.
    final groups = <DateTime, List<MoneyTransaction>>{};
    for (final t in list) {
      groups.putIfAbsent(Dates.day(t.date), () => []).add(t);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
              prefixIcon: Icon(CupertinoIcons.search, size: 18),
              hintText: 'Поиск: категория, комментарий, сумма'),
        ),
        const SizedBox(height: AppSpacing.sm),
        MonthSwitcher(month: _month, onChanged: (m) => setState(() => _month = m)),
        Segmented<String>(
          value: _type,
          items: const {'all': 'Все', 'expense': 'Расходы', 'income': 'Доходы'},
          onChanged: (v) => setState(() {
            _type = v;
            _categoryId = null;
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Expanded(
            child: SelectField<int?>(
              label: 'Категория',
              value: _categoryId,
              items: {
                null: 'Все категории',
                for (final c in s.categories)
                  if (_type == 'all' || c.type == _type) c.id: c.name,
              },
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: SelectField<int?>(
              label: 'Счёт',
              value: _accountId,
              items: {null: 'Все счета', for (final a in s.accounts) a.id: a.name},
              onChanged: (v) => setState(() => _accountId = v),
            ),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Row(children: [
            Expanded(child: MetricTile(label: 'Доходы', value: Money.format(sum.income), valueColor: p.positive)),
            Expanded(child: MetricTile(label: 'Расходы', value: Money.format(sum.expense), valueColor: p.negative)),
            Expanded(
                child: MetricTile(
                    label: 'Итог',
                    value: Money.format(sum.cashFlow, showSign: true),
                    valueColor: sum.cashFlow >= 0 ? p.positive : p.negative)),
          ]),
        ),
        if (list.isEmpty)
          const EmptyState(icon: CupertinoIcons.doc_text_search, title: 'Операций не найдено')
        else
          for (final g in groups.entries) ...[
            SectionHeader(Dates.relative(g.key) == Dates.short(g.key)
                ? Dates.long(g.key)
                : '${Dates.relative(g.key)}, ${Dates.short(g.key)}'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
              child: Column(children: [
                for (final t in g.value) _TxRow(t: t, s: s),
              ]),
            ),
          ],
      ],
    );
  }
}

class _TxRow extends ConsumerWidget {
  const _TxRow({required this.t, required this.s});
  final MoneyTransaction t;
  final FinanceSnapshot s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final cat = s.category(t.categoryId);
    final acc = s.account(t.accountId);
    final income = t.type == 'income';
    final row = ListRow(
      leading: IconBubble(AppIcons.of(cat?.icon), color: income ? p.positive : p.textSecondary, size: 36),
      title: cat?.name ?? 'Операция',
      subtitle: [acc?.name, t.comment, if (t.linkedKind != null) 'авто'].whereType<String>().join(' · '),
      trailing: Money.format(income ? t.amount : -t.amount, currency: acc?.currency ?? 'KZT', showSign: true),
      trailingColor: income ? p.positive : p.text,
      onTap: t.linkedKind != null
          ? () => showSnack(context, 'Операция создана из платежа — измените её в разделе кредитов/рассрочек')
          : () => showTransactionForm(context, tx: t),
    );
    if (t.linkedKind != null) return row;
    return Dismissible(
      key: ValueKey('tx${t.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: p.error.withValues(alpha: 0.2),
        child: Icon(CupertinoIcons.delete, color: p.error),
      ),
      confirmDismiss: (_) => confirmDelete(context, title: 'Удалить операцию?'),
      onDismissed: (_) => runGuarded(context, () => ref.read(financeRepositoryProvider).deleteTransaction(t.id)),
      child: row,
    );
  }
}

// ================================ STATS =====================================

class FinanceStatsScreen extends ConsumerStatefulWidget {
  const FinanceStatsScreen({super.key});
  @override
  ConsumerState<FinanceStatsScreen> createState() => _FinanceStatsScreenState();
}

class _FinanceStatsScreenState extends ConsumerState<FinanceStatsScreen> {
  DateTime _month = Dates.monthStart(DateTime.now());
  String _type = 'expense';

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Статистика',
      children: [AsyncView<FinanceSnapshot>(value: snap, builder: _body)],
    );
  }

  Widget _body(FinanceSnapshot s) {
    final p = AppPalette.of(context);
    final from = _month;
    final to = Dates.nextMonthStart(_month);
    final monthTx = s.transactions.where((t) => !t.date.isBefore(from) && t.date.isBefore(to)).toList();
    final sum = s.cashFlow(from, to);
    final byCat = FinanceCalc.byCategory(monthTx, type: _type).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = byCat.fold<int>(0, (a, e) => a + e.value);
    final colors = p.chartSeries;

    // 6 месяцев динамики.
    final bars = <BarItem>[];
    for (var i = 5; i >= 0; i--) {
      final m = DateTime(_month.year, _month.month - i);
      final cf = s.cashFlow(m, Dates.nextMonthStart(m));
      bars.add(BarItem(Dates.short(m).split(' ').last,
          [cf.income / Money.scale, cf.expense / Money.scale]));
    }

    // Бюджеты (лимит месяца или по умолчанию).
    final ym = _month.year * 100 + _month.month;
    final limits = <int, int>{};
    for (final b in s.budgets.where((b) => b.month == 0)) {
      limits[b.categoryId] = b.limitAmount;
    }
    for (final b in s.budgets.where((b) => b.month == ym)) {
      limits[b.categoryId] = b.limitAmount;
    }
    final spent = FinanceCalc.byCategory(monthTx, type: 'expense');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonthSwitcher(month: _month, onChanged: (m) => setState(() => _month = m ?? _month)),
        AppCard(
          child: Row(children: [
            Expanded(child: MetricTile(label: 'Income', value: Money.format(sum.income), valueColor: p.positive)),
            Expanded(child: MetricTile(label: 'Expense', value: Money.format(sum.expense), valueColor: p.negative)),
            Expanded(
                child: MetricTile(
                    label: 'Cash Flow',
                    value: Money.format(sum.cashFlow, showSign: true),
                    valueColor: sum.cashFlow >= 0 ? p.positive : p.negative)),
          ]),
        ),
        const SectionHeader('По категориям'),
        Segmented<String>(
          value: _type,
          items: const {'expense': 'Расходы', 'income': 'Доходы'},
          onChanged: (v) => setState(() => _type = v),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: byCat.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: Text('Нет операций за месяц')))
              : Column(children: [
                  DonutChart(
                    slices: [
                      for (var i = 0; i < byCat.length; i++)
                        DonutSlice(s.category(byCat[i].key)?.name ?? '', byCat[i].value.toDouble(),
                            colors[i % colors.length]),
                    ],
                    center: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(Money.format(total, compact: true),
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(_type == 'expense' ? 'расходы' : 'доходы',
                          style: Theme.of(context).textTheme.labelMedium),
                    ]),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ChartLegend([
                    for (var i = 0; i < byCat.length; i++)
                      (
                        s.category(byCat[i].key)?.name ?? '',
                        colors[i % colors.length],
                        '${Money.format(byCat[i].value)} · ${(byCat[i].value * 100 / total).round()}%'
                      ),
                  ]),
                ]),
        ),
        const SectionHeader('Динамика за 6 месяцев'),
        AppCard(
          child: Column(children: [
            GroupedBarChart(
              items: bars,
              colors: [p.positive, p.negative],
              format: (v) => v >= 1000000
                  ? '${(v / 1000000).toStringAsFixed(1)}м'
                  : (v >= 1000 ? '${(v / 1000).round()}к' : v.round().toString()),
            ),
            const SizedBox(height: AppSpacing.sm),
            ChartLegend([('Доходы', p.positive, null), ('Расходы', p.negative, null)]),
          ]),
        ),
        SectionHeader('Бюджеты', action: 'Настроить', onAction: () => _editBudgets(s)),
        if (limits.isEmpty)
          AppCard(
            onTap: () => _editBudgets(s),
            child: Text('Задайте лимиты расходов по категориям', style: TextStyle(color: p.textSecondary)),
          )
        else
          AppCard(
            child: Column(children: [
              for (final e in limits.entries) ...[
                Row(children: [
                  Expanded(child: Text(s.category(e.key)?.name ?? '')),
                  Text('${Money.format(spent[e.key] ?? 0)} / ${Money.format(e.value)}',
                      style: TextStyle(
                          fontSize: 12,
                          color: (spent[e.key] ?? 0) > e.value ? p.error : p.textSecondary)),
                ]),
                const SizedBox(height: 6),
                ProgressBar((spent[e.key] ?? 0) / e.value,
                    color: (spent[e.key] ?? 0) > e.value ? p.error : null),
                const SizedBox(height: AppSpacing.md),
              ],
            ]),
          ),
      ],
    );
  }

  Future<void> _editBudgets(FinanceSnapshot s) async {
    final cats = s.categoriesOf('expense');
    final controllers = {
      for (final c in cats)
        c.id: TextEditingController(
            text: () {
              final b = s.budgets.where((b) => b.categoryId == c.id && b.month == 0);
              return b.isEmpty ? '' : Money.toInput(b.first.limitAmount);
            }()),
    };
    await showFormSheet(context,
        title: 'Месячные бюджеты',
        builder: (ctx) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Лимит действует на каждый месяц. Пустое поле — без лимита.',
                    style: Theme.of(ctx).textTheme.bodySmall),
                formGap,
                for (final c in cats) ...[
                  MoneyField(controller: controllers[c.id]!, label: c.name, required: false, allowZero: true),
                  formGap,
                ],
                FilledButton(
                  onPressed: () async {
                    final repo = ref.read(financeRepositoryProvider);
                    for (final e in controllers.entries) {
                      await repo.setBudget(e.key, Money.parse(e.value.text) ?? 0);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            ));
  }
}
