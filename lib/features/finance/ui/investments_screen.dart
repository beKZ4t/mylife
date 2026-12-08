import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../data/finance_repository.dart';
import '../domain/investment_calc.dart';
import '../domain/ledger.dart';
import '../providers/finance_providers.dart';

String _pct(double? r) => r == null ? '—' : '${r >= 0 ? '+' : ''}${(r * 100).toStringAsFixed(2)}%';

class InvestmentsScreen extends ConsumerWidget {
  const InvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Акции и инвестиции',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => _addPosition(context, ref))],
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            final p = AppPalette.of(context);
            if (s.positions.isEmpty) {
              return EmptyState(
                icon: CupertinoIcons.graph_square,
                title: 'Портфель пуст',
                message: 'Добавьте бумагу и сделку покупки. Цены вводятся вручную.',
                actionLabel: 'Добавить бумагу',
                onAction: () => _addPosition(context, ref),
              );
            }
            var mv = 0, cost = 0, realized = 0, divs = 0;
            var missing = 0;
            for (final v in s.positions) {
              final c = v.position.currency;
              int k(int x) => s.converter.toKzt(x, c) ?? 0;
              cost += k(v.summary.costBasis);
              realized += k(v.summary.realizedPnl);
              divs += k(v.summary.dividends);
              if (v.summary.quantity > 0 && v.summary.marketValue == null) missing++;
              mv += k(v.summary.marketValue ?? v.summary.costBasis);
            }
            final unrealized = mv - cost;
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                gradient: true,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  MetricTile(
                    label: 'Стоимость портфеля',
                    value: Money.format(mv),
                    large: true,
                    caption: missing > 0 ? 'Для $missing поз. нет цены — взята себестоимость' : null,
                    captionColor: p.warning,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(children: [
                    Expanded(
                        child: MetricTile(
                            label: 'Нереализованная',
                            value: Money.format(unrealized, showSign: true),
                            valueColor: unrealized >= 0 ? p.positive : p.negative)),
                    Expanded(
                        child: MetricTile(
                            label: 'Реализованная',
                            value: Money.format(realized, showSign: true),
                            valueColor: realized >= 0 ? p.positive : p.negative)),
                    Expanded(child: MetricTile(label: 'Дивиденды', value: Money.format(divs))),
                  ]),
                ]),
              ),
              const SectionHeader('Позиции'),
              for (final v in s.positions) ...[
                AppCard(
                  onTap: () => context.go('/finance/investments/${v.position.id}'),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(v.position.ticker, style: Theme.of(context).textTheme.titleSmall),
                        Text(
                            '${v.position.company} · ${InvestmentCalc.formatQty(v.summary.quantity)} шт.',
                            style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(
                          v.summary.marketValue == null
                              ? 'нет цены'
                              : Money.format(v.summary.marketValue!, currency: v.position.currency),
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(_pct(v.summary.returnRatio),
                          style: TextStyle(
                              fontSize: 12,
                              color: (v.summary.totalReturn ?? 0) >= 0 ? p.positive : p.negative)),
                    ]),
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

  Future<void> _addPosition(BuildContext context, WidgetRef ref) async {
    final company = TextEditingController();
    final ticker = TextEditingController();
    final exchange = TextEditingController();
    final price = TextEditingController();
    var currency = 'KZT';
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Новая бумага',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextFormField(
                      controller: ticker,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: 'Тикер'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Укажите тикер' : null),
                  formGap,
                  TextFormField(controller: company, decoration: const InputDecoration(labelText: 'Название компании')),
                  formGap,
                  SuggestField(controller: exchange, label: 'Биржа', suggestions: const ['KASE', 'AIX', 'NASDAQ', 'NYSE', 'MOEX']),
                  formGap,
                  SelectField<String>(
                      label: 'Валюта',
                      value: currency,
                      items: {for (final c in Money.supportedCurrencies) c: c},
                      onChanged: (v) => set(() => currency = v ?? 'KZT')),
                  formGap,
                  MoneyField(controller: price, label: 'Текущая цена (необязательно)', currency: currency, required: false),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      final ok = await runGuarded(
                          ctx,
                          () => ref.read(financeRepositoryProvider).addPosition(
                              company: company.text,
                              ticker: ticker.text,
                              exchange: exchange.text,
                              currency: currency,
                              currentPrice: Money.parse(price.text)));
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'),
                  ),
                ]),
              ),
            ));
  }
}

class PositionDetailScreen extends ConsumerWidget {
  const PositionDetailScreen({super.key, required this.positionId});
  final int positionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final s = ref.watch(financeSnapshotProvider).value;
    final v = s?.positions.where((x) => x.position.id == positionId).firstOrNull;
    if (s == null || v == null) return const PageScaffold(title: 'Позиция', children: []);
    final pos = v.position;
    final sum = v.summary;
    final cur = pos.currency;
    String m(int x, {bool sign = false}) => Money.format(x, currency: cur, showSign: sign);
    final repo = ref.read(financeRepositoryProvider);

    final history = <(DateTime, String, String, int, VoidCallback)>[
      for (final t in v.trades)
        (
          t.date,
          t.type == 'buy' ? 'Покупка' : 'Продажа',
          '${InvestmentCalc.formatQty(t.quantity)} × ${m(t.price)}${t.fee > 0 ? ', комиссия ${m(t.fee)}' : ''}',
          t.type == 'buy' ? -(InvestmentMath.gross(t.quantity, t.price) + t.fee) : InvestmentMath.gross(t.quantity, t.price) - t.fee,
          () => _delete(context, () => repo.deleteTrade(t.id)),
        ),
      for (final d in v.dividends)
        (d.date, 'Дивиденды', d.tax > 0 ? 'налог ${m(d.tax)}' : '', d.amount,
            () => _delete(context, () => repo.deleteDividend(d.id))),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    return PageScaffold(
      title: pos.ticker,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: 'Удалить ${pos.ticker}?', message: 'Все сделки и дивиденды будут удалены.');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deletePosition(pos.id));
                if (context.mounted) context.pop();
              }
            }
          },
          itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Удалить позицию'))],
        ),
      ],
      children: [
        AppCard(
          gradient: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text([pos.company, pos.exchange].whereType<String>().join(' · '),
                style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(sum.marketValue == null ? 'Цена не указана' : m(sum.marketValue!),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: MetricTile(label: 'Количество', value: InvestmentCalc.formatQty(sum.quantity))),
              Expanded(child: MetricTile(label: 'Средняя цена', value: m(sum.averagePrice))),
              Expanded(
                  child: MetricTile(
                      label: 'Текущая цена',
                      value: pos.currentPrice == null ? '—' : m(pos.currentPrice!),
                      caption: pos.priceUpdatedAt == null ? null : Dates.numeric(pos.priceUpdatedAt!))),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(
                  child: MetricTile(
                      label: 'Нереализованная',
                      value: sum.unrealizedPnl == null ? '—' : m(sum.unrealizedPnl!, sign: true),
                      valueColor: (sum.unrealizedPnl ?? 0) >= 0 ? p.positive : p.negative)),
              Expanded(
                  child: MetricTile(
                      label: 'Реализованная',
                      value: m(sum.realizedPnl, sign: true),
                      valueColor: sum.realizedPnl >= 0 ? p.positive : p.negative)),
              Expanded(child: MetricTile(label: 'Доходность', value: _pct(sum.returnRatio))),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Себестоимость', value: m(sum.costBasis))),
              Expanded(child: MetricTile(label: 'Комиссии', value: m(sum.fees))),
              Expanded(child: MetricTile(label: 'Дивиденды', value: m(sum.dividends))),
            ]),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => _trade(context, ref, s, 'buy'), child: const Text('Купить'))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: OutlinedButton(
                  onPressed: sum.quantity > 0 ? () => _trade(context, ref, s, 'sell') : null,
                  child: const Text('Продать'))),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => _price(context, ref), child: const Text('Обновить цену'))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: OutlinedButton(onPressed: () => _dividend(context, ref, s), child: const Text('Дивиденды'))),
        ]),
        const SectionHeader('История операций'),
        if (history.isEmpty)
          const EmptyState(icon: CupertinoIcons.clock, title: 'Сделок пока нет')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final h in history)
                ListRow(
                  title: h.$2,
                  subtitle: '${Dates.numeric(h.$1)}${h.$3.isEmpty ? '' : ' · ${h.$3}'}',
                  trailing: m(h.$4, sign: true),
                  trailingColor: h.$4 >= 0 ? p.positive : p.text,
                  onTap: h.$5,
                ),
            ]),
          ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, Future<void> Function() f) async {
    final ok = await confirmDelete(context, title: 'Удалить запись?');
    if (ok && context.mounted) await runGuarded(context, f);
  }

  Future<void> _price(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Текущая цена',
        builder: (ctx) => Form(
              key: form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                MoneyField(controller: c, label: 'Цена за 1 бумагу', autofocus: true),
                const SizedBox(height: 4),
                Text('Котировки не загружаются из интернета — введите цену вручную.',
                    style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      await ref.read(financeRepositoryProvider).updatePrice(positionId, Money.parse(c.text)!);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить')),
              ]),
            ));
  }

  Future<void> _trade(BuildContext context, WidgetRef ref, FinanceSnapshot s, String type) async {
    final v = s.positions.firstWhere((x) => x.position.id == positionId);
    final qty = TextEditingController();
    final price = TextEditingController(
        text: v.position.currentPrice == null ? '' : Money.toInput(v.position.currentPrice!));
    final fee = TextEditingController();
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: type == 'buy' ? 'Покупка ${v.position.ticker}' : 'Продажа ${v.position.ticker}',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  NumberField(
                      controller: qty,
                      label: type == 'sell'
                          ? 'Количество (доступно ${InvestmentCalc.formatQty(v.summary.quantity)})'
                          : 'Количество',
                      validator: (x) => InvestmentCalc.parseQty(x ?? '') == null ? 'Укажите количество' : null),
                  formGap,
                  MoneyField(controller: price, label: 'Цена за 1 бумагу', currency: v.position.currency),
                  formGap,
                  MoneyField(controller: fee, label: 'Комиссия', currency: v.position.currency, required: false, allowZero: true),
                  formGap,
                  SelectField<int?>(
                    label: type == 'buy' ? 'Списать со счёта' : 'Зачислить на счёт',
                    value: accountId,
                    items: {
                      null: 'Не связывать со счётом',
                      for (final a in s.accounts.where((a) => !a.archived && a.currency == v.position.currency))
                        a.id: a.name,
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
                          () => ref.read(financeRepositoryProvider).addTrade(
                              positionId: positionId,
                              type: type,
                              quantity: InvestmentCalc.parseQty(qty.text)!,
                              price: Money.parse(price.text)!,
                              fee: Money.parse(fee.text) ?? 0,
                              date: date,
                              accountId: accountId));
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'),
                  ),
                ]),
              ),
            ));
  }

  Future<void> _dividend(BuildContext context, WidgetRef ref, FinanceSnapshot s) async {
    final v = s.positions.firstWhere((x) => x.position.id == positionId);
    final amount = TextEditingController();
    final tax = TextEditingController();
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Дивиденды',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  MoneyField(controller: amount, label: 'Сумма к получению (после налога)', currency: v.position.currency),
                  formGap,
                  MoneyField(controller: tax, label: 'Удержанный налог', currency: v.position.currency, required: false, allowZero: true),
                  formGap,
                  SelectField<int?>(
                    label: 'Зачислено на счёт',
                    value: accountId,
                    items: {
                      null: 'Не связывать',
                      for (final a in s.accounts.where((a) => !a.archived && a.currency == v.position.currency))
                        a.id: a.name,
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
                          () => ref.read(financeRepositoryProvider).addDividend(
                              positionId: positionId,
                              amount: Money.parse(amount.text)!,
                              tax: Money.parse(tax.text) ?? 0,
                              date: date,
                              accountId: accountId));
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'),
                  ),
                ]),
              ),
            ));
  }
}
