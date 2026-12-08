import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/page.dart';
import '../data/finance_repository.dart';
import '../domain/net_worth.dart';
import '../providers/finance_providers.dart';

class NetWorthScreen extends ConsumerWidget {
  const NetWorthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    final history = ref.watch(netWorthHistoryProvider).value ?? const [];
    return PageScaffold(
      title: 'Чистый капитал',
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            final p = AppPalette.of(context);
            final nw = s.netWorth;
            final colors = p.chartSeries;
            final assetEntries = nw.assetsByGroup.entries.where((e) => e.value != 0).toList();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                gradient: true,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  MetricTile(label: 'Net Worth = Активы − Обязательства', value: Money.format(nw.netWorth), large: true),
                  const SizedBox(height: AppSpacing.lg),
                  Row(children: [
                    Expanded(child: MetricTile(label: 'Активы', value: Money.format(nw.assets), valueColor: p.positive)),
                    Expanded(
                        child: MetricTile(
                            label: 'Обязательства', value: Money.format(nw.liabilities), valueColor: p.negative)),
                  ]),
                ]),
              ),
              const SectionHeader('Структура активов'),
              AppCard(
                child: assetEntries.isEmpty
                    ? const Text('Активов пока нет')
                    : Row(children: [
                        DonutChart(
                          size: 130,
                          slices: [
                            for (var i = 0; i < assetEntries.length; i++)
                              DonutSlice(NetWorthCalc.assetGroups[assetEntries[i].key]!,
                                  assetEntries[i].value.abs().toDouble(), colors[i % colors.length]),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: ChartLegend([
                            for (var i = 0; i < assetEntries.length; i++)
                              (NetWorthCalc.assetGroups[assetEntries[i].key]!, colors[i % colors.length], null),
                          ]),
                        ),
                      ]),
              ),
              const SectionHeader('Активы'),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                child: Column(children: [
                  for (final e in NetWorthCalc.assetGroups.entries)
                    ListRow(title: e.value, trailing: Money.format(nw.assetsByGroup[e.key] ?? 0)),
                ]),
              ),
              const SectionHeader('Обязательства'),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                child: Column(children: [
                  for (final e in NetWorthCalc.liabilityGroups.entries)
                    ListRow(
                        title: e.value,
                        trailing: Money.format(nw.liabilitiesByGroup[e.key] ?? 0),
                        trailingColor: (nw.liabilitiesByGroup[e.key] ?? 0) > 0 ? p.negative : null),
                ]),
              ),
              if (nw.excluded.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Text(
                    'Не учтено (нет курса валюты): ${nw.excluded.map((e) => '${e.title} ${Money.format(e.amount, currency: e.currency)}').join(', ')}',
                    style: TextStyle(color: p.warning, fontSize: 13),
                  ),
                ),
              ],
              const SectionHeader('История по месяцам'),
              AppCard(
                child: Column(children: [
                  TimeLineChart(
                    points: [
                      for (final h in history)
                        SeriesPoint(DateTime(h.month ~/ 100, h.month % 100), h.netWorth / Money.scale),
                    ],
                    format: (v) => v.abs() >= 1000000
                        ? '${(v / 1000000).toStringAsFixed(1)}м'
                        : '${(v / 1000).round()}к',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Снимок капитала сохраняется автоматически один раз в месяц (последнее значение месяца).',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Каждый объект учитывается один раз: депозиты (включая Отбасы) — отдельно от счетов, '
                'акции — по текущей цене (или себестоимости, если цена не указана), '
                'личные долги — либо актив, либо обязательство.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ]);
          },
        ),
      ],
    );
  }
}
