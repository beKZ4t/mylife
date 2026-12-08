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
import '../providers/finance_providers.dart';

class InstallmentsScreen extends ConsumerWidget {
  const InstallmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Рассрочки',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showInstallmentForm(context))],
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            final p = AppPalette.of(context);
            if (s.installments.isEmpty) {
              return EmptyState(
                  icon: CupertinoIcons.calendar_badge_plus,
                  title: 'Рассрочек нет',
                  actionLabel: 'Добавить рассрочку',
                  onAction: () => showInstallmentForm(context));
            }
            final active = s.installments.where((i) => !i.summary.isClosed);
            final remaining = active.fold<int>(0, (a, i) => a + i.summary.remaining);
            final monthly = active.fold<int>(0, (a, i) => a + i.installment.monthlyPayment);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                gradient: true,
                child: Row(children: [
                  Expanded(child: MetricTile(label: 'Остаток', value: Money.format(remaining), large: true)),
                  Expanded(child: MetricTile(label: 'В месяц', value: Money.format(monthly))),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final v in s.installments) ...[
                AppCard(
                  onTap: () => context.go('/finance/installments/${v.installment.id}'),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(v.installment.name, style: Theme.of(context).textTheme.titleSmall)),
                      if (v.summary.isClosed)
                        const StatusBadge('Закрыта')
                      else if (v.summary.isOverdue)
                        StatusBadge('Просрочка: ${v.summary.overduePayments}', color: p.error)
                      else if (v.summary.nextDate != null)
                        StatusBadge(Dates.relative(v.summary.nextDate!), color: p.info),
                    ]),
                    const SizedBox(height: AppSpacing.sm),
                    ProgressBar(v.installment.months == 0 ? 1 : v.summary.paymentsMade / v.installment.months),
                    const SizedBox(height: 6),
                    Text(
                        '${v.summary.paymentsMade} из ${v.installment.months} платежей · '
                        'осталось ${Money.format(v.summary.remaining)}',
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

Future<void> showInstallmentForm(BuildContext context, {Installment? item}) => showFormSheet(context,
    title: item == null ? 'Новая рассрочка' : 'Редактировать рассрочку',
    builder: (_) => _InstallmentForm(item: item));

class _InstallmentForm extends ConsumerStatefulWidget {
  const _InstallmentForm({this.item});
  final Installment? item;
  @override
  ConsumerState<_InstallmentForm> createState() => _InstallmentFormState();
}

class _InstallmentFormState extends ConsumerState<_InstallmentForm> {
  final _form = GlobalKey<FormState>();
  late final i = widget.item;
  late final _name = TextEditingController(text: i?.name);
  late final _store = TextEditingController(text: i?.store);
  late final _bank = TextEditingController(text: i?.bank);
  late final _total = TextEditingController(text: i == null ? '' : Money.toInput(i!.totalPrice));
  late final _down = TextEditingController(text: i == null || i!.downPayment == 0 ? '' : Money.toInput(i!.downPayment));
  late final _months = TextEditingController(text: i?.months.toString());
  late final _monthly = TextEditingController(text: i == null ? '' : Money.toInput(i!.monthlyPayment));
  late DateTime _first = i?.firstPaymentDate ?? Dates.addMonths(Dates.today(), 1);

  void _autoMonthly() {
    final total = Money.parse(_total.text) ?? 0;
    final down = Money.parse(_down.text) ?? 0;
    final n = int.tryParse(_months.text) ?? 0;
    if (n > 0 && total > down) {
      _monthly.text = Money.toInput(((total - down) + n - 1) ~/ n);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название покупки'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Введите название' : null),
        formGap,
        TextFormField(controller: _store, decoration: const InputDecoration(labelText: 'Магазин')),
        formGap,
        SuggestField(controller: _bank, label: 'Банк', suggestions: AppIcons.defaultBanks),
        formGap,
        MoneyField(controller: _total, label: 'Полная стоимость'),
        formGap,
        MoneyField(controller: _down, label: 'Первоначальный взнос', required: false, allowZero: true),
        formGap,
        NumberField(
            controller: _months,
            label: 'Количество месяцев',
            decimal: false,
            validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Укажите срок' : null),
        formGap,
        Row(children: [
          Expanded(child: MoneyField(controller: _monthly, label: 'Ежемесячный платёж')),
          IconButton(
              tooltip: 'Рассчитать',
              onPressed: () => setState(_autoMonthly),
              icon: const Icon(CupertinoIcons.wand_stars)),
        ]),
        formGap,
        DateField(label: 'Дата первого платежа', value: _first, onChanged: (v) => setState(() => _first = v ?? _first)),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(financeRepositoryProvider);
    String? c(TextEditingController t) => t.text.trim().isEmpty ? null : t.text.trim();
    final ok = await runGuarded(context, () async {
      if (i == null) {
        await repo.addInstallment(InstallmentsCompanion.insert(
          name: _name.text.trim(),
          store: Value(c(_store)),
          bank: Value(c(_bank)),
          totalPrice: Money.parse(_total.text)!,
          downPayment: Value(Money.parse(_down.text) ?? 0),
          months: int.parse(_months.text),
          monthlyPayment: Money.parse(_monthly.text)!,
          firstPaymentDate: _first,
          createdAt: DateTime.now(),
        ));
      } else {
        await repo.updateInstallment(i!.copyWith(
          name: _name.text.trim(),
          store: Value(c(_store)),
          bank: Value(c(_bank)),
          totalPrice: Money.parse(_total.text)!,
          downPayment: Money.parse(_down.text) ?? 0,
          months: int.parse(_months.text),
          monthlyPayment: Money.parse(_monthly.text)!,
          firstPaymentDate: _first,
        ));
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

class InstallmentDetailScreen extends ConsumerWidget {
  const InstallmentDetailScreen({super.key, required this.installmentId});
  final int installmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final s = ref.watch(financeSnapshotProvider).value;
    final v = s?.installments.where((x) => x.installment.id == installmentId).firstOrNull;
    if (s == null || v == null) return const PageScaffold(title: 'Рассрочка', children: []);
    final inst = v.installment;
    final sum = v.summary;
    final repo = ref.read(financeRepositoryProvider);
    return PageScaffold(
      title: inst.name,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'edit') showInstallmentForm(context, item: inst);
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: 'Удалить рассрочку?', message: 'Платежи и связанные расходы тоже будут удалены.');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deleteInstallment(inst.id));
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
                label: [inst.store, inst.bank].whereType<String>().join(' · '),
                value: Money.format(sum.remaining),
                caption: 'остаток к оплате',
                large: true),
            const SizedBox(height: AppSpacing.md),
            ProgressBar(inst.months == 0 ? 1 : sum.paymentsMade / inst.months),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: MetricTile(label: 'Стоимость', value: Money.format(inst.totalPrice))),
              Expanded(child: MetricTile(label: 'Взнос', value: Money.format(inst.downPayment))),
              Expanded(child: MetricTile(label: 'Платёж', value: Money.format(inst.monthlyPayment))),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Осталось платежей', value: '${sum.paymentsLeft}')),
              Expanded(
                  child: MetricTile(
                      label: 'Следующий',
                      value: sum.nextDate == null ? '—' : Dates.numeric(sum.nextDate!),
                      valueColor: sum.isOverdue ? p.error : null)),
              Expanded(
                  child: MetricTile(
                      label: 'Просрочки',
                      value: '${sum.overduePayments}',
                      valueColor: sum.isOverdue ? p.error : null)),
            ]),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!sum.isClosed)
          Row(children: [
            Expanded(
                child: FilledButton(
                    onPressed: () => _pay(context, ref, s,
                        amount: sum.remaining < inst.monthlyPayment ? sum.remaining : inst.monthlyPayment),
                    child: const Text('Оплатить платёж'))),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
                child: OutlinedButton(
                    onPressed: () => _pay(context, ref, s, amount: sum.remaining, early: true),
                    child: const Text('Закрыть досрочно'))),
          ]),
        const SectionHeader('История платежей'),
        if (v.payments.isEmpty)
          const EmptyState(icon: CupertinoIcons.clock, title: 'Платежей пока нет')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final pay in v.payments)
                ListRow(
                  title: Dates.numeric(pay.date),
                  subtitle: pay.kind == 'early' ? 'Досрочное закрытие' : 'Платёж',
                  trailing: Money.format(pay.amount),
                  onTap: () async {
                    final ok = await confirmDelete(context, title: 'Удалить платёж?');
                    if (ok && context.mounted) {
                      await runGuarded(context, () => repo.deleteInstallmentPayment(pay.id));
                    }
                  },
                ),
            ]),
          ),
      ],
    );
  }

  Future<void> _pay(BuildContext context, WidgetRef ref, FinanceSnapshot s,
      {required int amount, bool early = false}) async {
    final c = TextEditingController(text: Money.toInput(amount));
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: early ? 'Досрочное закрытие' : 'Оплата платежа',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  MoneyField(controller: c),
                  formGap,
                  SelectField<int?>(
                    label: 'Списать со счёта',
                    value: accountId,
                    items: {
                      null: 'Не списывать',
                      for (final a in s.accounts.where((a) => !a.archived && a.currency == 'KZT')) a.id: a.name,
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
                          () => ref.read(financeRepositoryProvider).payInstallment(
                              installmentId: installmentId,
                              amount: Money.parse(c.text)!,
                              date: date,
                              early: early,
                              accountId: accountId));
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Оплатить'),
                  ),
                ]),
              ),
            ));
  }
}
