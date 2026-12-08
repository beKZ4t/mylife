import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page.dart';
import '../data/finance_repository.dart';
import '../providers/finance_providers.dart';
import 'finance_forms.dart';

class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Финансы',
      largeTitle: true,
      actions: [
        IconButton(
            icon: const Icon(CupertinoIcons.arrow_right_arrow_left),
            tooltip: 'Перевод',
            onPressed: () => showTransferForm(context)),
      ],
      children: [
        AsyncView<FinanceSnapshot>(value: snap, builder: (s) => _Body(s)),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.s);
  final FinanceSnapshot s;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final month = s.currentMonth;
    final nw = s.netWorth;
    String m(int v) => Money.format(v);
    final otbasy = s.deposits.where((d) => d.deposit.isOtbasy && !d.deposit.closed);
    final deposits = s.deposits.where((d) => !d.deposit.closed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          gradient: true,
          onTap: () => context.go('/finance/net-worth'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MetricTile(label: 'Общий капитал (чистый)', value: m(nw.netWorth), large: true),
              const SizedBox(height: AppSpacing.lg),
              Row(children: [
                Expanded(
                    child: MetricTile(
                        label: 'Активы', value: m(nw.assets), valueColor: p.positive)),
                Expanded(
                    child: MetricTile(
                        label: 'Обязательства',
                        value: m(nw.liabilities),
                        valueColor: nw.liabilities > 0 ? p.negative : null)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          onTap: () => context.go('/finance/stats'),
          child: Row(children: [
            Expanded(
                child: MetricTile(
                    label: 'Доходы, месяц', value: m(month.income), valueColor: p.positive)),
            Expanded(
                child: MetricTile(
                    label: 'Расходы, месяц', value: m(month.expense), valueColor: p.negative)),
            Expanded(
                child: MetricTile(
                    label: 'Cash Flow',
                    value: Money.format(month.cashFlow, showSign: true),
                    valueColor: month.cashFlow >= 0 ? p.positive : p.negative)),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => showTransactionForm(context, type: 'expense'),
              icon: const Icon(CupertinoIcons.minus),
              label: const Text('Расход'),
              style: FilledButton.styleFrom(
                  backgroundColor: p.error.withValues(alpha: 0.18), foregroundColor: p.error),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => showTransactionForm(context, type: 'income'),
              icon: const Icon(CupertinoIcons.plus),
              label: const Text('Доход'),
            ),
          ),
        ]),
        const SectionHeader('Разделы'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
          child: Column(children: [
            _row(context, CupertinoIcons.creditcard_fill, 'Банковские счета',
                '${s.accounts.where((a) => !a.archived).length} счетов',
                m(nw.assetsByGroup['bank']! + nw.assetsByGroup['cash']!), '/finance/accounts'),
            _row(context, CupertinoIcons.list_bullet, 'Доходы и расходы',
                '${s.transactions.length} операций', null, '/finance/transactions'),
            _row(context, CupertinoIcons.chart_bar_alt_fill, 'Статистика и бюджеты',
                'Месяц, категории, графики', null, '/finance/stats'),
            _row(context, CupertinoIcons.lock_shield_fill, 'Депозиты',
                '${deposits.length} активных', m(nw.assetsByGroup['deposits']!), '/finance/deposits'),
            if (otbasy.isNotEmpty)
              _row(context, CupertinoIcons.house_fill, 'Отбасы банк', otbasy.first.deposit.name,
                  Money.format(otbasy.first.summary.balance),
                  '/finance/deposits/${otbasy.first.deposit.id}'),
            _row(context, CupertinoIcons.graph_square_fill, 'Акции и инвестиции',
                '${s.positions.where((x) => x.summary.quantity > 0).length} позиций',
                m(nw.assetsByGroup['investments']!), '/finance/investments'),
            _row(context, CupertinoIcons.money_dollar_circle_fill, 'Кредиты',
                '${s.loans.where((l) => !l.loan.closed).length} активных',
                m(nw.liabilitiesByGroup['loans']!), '/finance/loans'),
            _row(context, CupertinoIcons.calendar_badge_plus, 'Рассрочки',
                '${s.installments.where((i) => !i.summary.isClosed).length} активных',
                m(nw.liabilitiesByGroup['installments']!), '/finance/installments'),
            _row(context, CupertinoIcons.person_2_fill, 'Личные долги',
                'Мне должны ${m(nw.assetsByGroup['receivables']!)}',
                m(nw.liabilitiesByGroup['payables']!), '/finance/debts'),
            _row(context, CupertinoIcons.chart_pie_fill, 'Чистый капитал',
                'Активы − обязательства', m(nw.netWorth), '/finance/net-worth', last: true),
          ]),
        ),
        if (s.netWorth.excluded.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () => context.go('/more/settings'),
            child: Text(
              'Не задан курс для: ${s.netWorth.excluded.map((e) => e.currency).toSet().join(', ')}. '
              'Эти позиции не входят в итоги. Задайте курс в настройках.',
              style: TextStyle(color: p.warning, fontSize: 13),
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(BuildContext context, IconData icon, String title, String sub, String? value,
      String route, {bool last = false}) {
    return Column(children: [
      ListRow(
        leading: IconBubble(icon, size: 36),
        title: title,
        subtitle: sub,
        trailing: value,
        onTap: () => context.go(route),
      ),
      if (!last) const Divider(height: 1, indent: 48),
    ]);
  }
}
