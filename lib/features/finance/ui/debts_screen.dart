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
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../data/finance_repository.dart';
import '../domain/credit_calc.dart';
import '../providers/finance_providers.dart';

Color _statusColor(BuildContext c, DebtStatus s) {
  final p = AppPalette.of(c);
  return switch (s) {
    DebtStatus.overdue => p.error,
    DebtStatus.partial => p.warning,
    DebtStatus.closed || DebtStatus.forgiven => p.textSecondary,
    DebtStatus.open => p.info,
  };
}

class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key});
  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  String _dir = 'owes_me';
  bool _showClosed = false;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Личные долги',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showDebtForm(context, direction: _dir))],
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            final p = AppPalette.of(context);
            var owesMe = 0, iOwe = 0;
            for (final d in s.debts) {
              final v = s.converter.toKzt(d.summary.remaining, d.debt.currency) ?? 0;
              if (d.debt.direction == 'owes_me') {
                owesMe += v;
              } else {
                iOwe += v;
              }
            }
            final list = s.debts
                .where((d) => d.debt.direction == _dir)
                .where((d) => _showClosed || d.summary.remaining > 0)
                .toList()
              ..sort((a, b) => (a.debt.dueDate ?? DateTime(9999)).compareTo(b.debt.dueDate ?? DateTime(9999)));
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                child: Row(children: [
                  Expanded(child: MetricTile(label: 'Мне должны', value: Money.format(owesMe), valueColor: p.positive)),
                  Expanded(child: MetricTile(label: 'Я должен', value: Money.format(iOwe), valueColor: iOwe > 0 ? p.negative : null)),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              Segmented<String>(
                value: _dir,
                items: const {'owes_me': 'Мне должны', 'i_owe': 'Я должен'},
                onChanged: (v) => setState(() => _dir = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Показывать закрытые'),
                value: _showClosed,
                onChanged: (v) => setState(() => _showClosed = v),
              ),
              if (list.isEmpty)
                EmptyState(
                    icon: CupertinoIcons.person_2,
                    title: 'Записей нет',
                    actionLabel: 'Добавить',
                    onAction: () => showDebtForm(context, direction: _dir))
              else
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                  child: Column(children: [
                    for (final d in list)
                      ListRow(
                        title: d.debt.personName,
                        subtitle: [
                          d.summary.status.label,
                          if (d.debt.dueDate != null) 'до ${Dates.numeric(d.debt.dueDate!)}',
                        ].join(' · '),
                        trailing: Money.format(d.summary.remaining, currency: d.debt.currency),
                        trailingColor: _statusColor(context, d.summary.status),
                        trailingSub: 'из ${Money.format(d.debt.amount, currency: d.debt.currency)}',
                        onTap: () => context.go('/finance/debts/${d.debt.id}'),
                      ),
                  ]),
                ),
            ]);
          },
        ),
      ],
    );
  }
}

Future<void> showDebtForm(BuildContext context, {String direction = 'owes_me', PersonalDebt? debt}) =>
    showFormSheet(context,
        title: debt == null ? 'Новый долг' : 'Редактировать долг',
        builder: (_) => _DebtForm(direction: debt?.direction ?? direction, debt: debt));

class _DebtForm extends ConsumerStatefulWidget {
  const _DebtForm({required this.direction, this.debt});
  final String direction;
  final PersonalDebt? debt;
  @override
  ConsumerState<_DebtForm> createState() => _DebtFormState();
}

class _DebtFormState extends ConsumerState<_DebtForm> {
  final _form = GlobalKey<FormState>();
  late final d = widget.debt;
  late String _dir = widget.direction;
  late final _name = TextEditingController(text: d?.personName);
  late final _amount = TextEditingController(text: d == null ? '' : Money.toInput(d!.amount));
  late final _comment = TextEditingController(text: d?.comment);
  late DateTime _date = d?.date ?? DateTime.now();
  late DateTime? _due = d?.dueDate;
  late int? _accountId = d?.accountId;
  late String _currency = d?.currency ?? 'KZT';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(financeSnapshotProvider).value;
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (d == null) ...[
          Segmented<String>(
            value: _dir,
            items: const {'owes_me': 'Человек должен мне', 'i_owe': 'Я должен человеку'},
            onChanged: (v) => setState(() => _dir = v),
          ),
          formGap,
        ],
        TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Имя'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Введите имя' : null),
        formGap,
        SelectField<String>(
            label: 'Валюта',
            value: _currency,
            items: {for (final c in Money.supportedCurrencies) c: c},
            onChanged: (v) => setState(() => _currency = v ?? 'KZT')),
        formGap,
        MoneyField(controller: _amount, currency: _currency),
        formGap,
        DateField(label: 'Дата', value: _date, onChanged: (v) => setState(() => _date = v ?? _date)),
        formGap,
        DateField(label: 'Дата возврата', value: _due, clearable: true, onChanged: (v) => setState(() => _due = v)),
        formGap,
        SelectField<int?>(
          label: _dir == 'owes_me' ? 'Деньги выданы со счёта' : 'Деньги получены на счёт',
          value: _accountId,
          items: {
            null: 'Не связывать со счётом',
            for (final a in (s?.accounts ?? const <Account>[]).where((a) => !a.archived && a.currency == _currency))
              a.id: a.name,
          },
          onChanged: (v) => setState(() => _accountId = v),
        ),
        formGap,
        TextFormField(controller: _comment, decoration: const InputDecoration(labelText: 'Комментарий')),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(financeRepositoryProvider);
    final comment = _comment.text.trim().isEmpty ? null : _comment.text.trim();
    final ok = await runGuarded(context, () async {
      if (d == null) {
        await repo.addDebt(
            direction: _dir,
            personName: _name.text,
            amount: Money.parse(_amount.text)!,
            currency: _currency,
            date: _date,
            dueDate: _due,
            comment: comment,
            accountId: _accountId);
      } else {
        await repo.updateDebt(d!.copyWith(
          personName: _name.text.trim(),
          amount: Money.parse(_amount.text)!,
          currency: _currency,
          date: _date,
          dueDate: Value(_due),
          comment: Value(comment),
          accountId: Value(_accountId),
        ));
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

class DebtDetailScreen extends ConsumerWidget {
  const DebtDetailScreen({super.key, required this.debtId});
  final int debtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final s = ref.watch(financeSnapshotProvider).value;
    final v = s?.debts.where((x) => x.debt.id == debtId).firstOrNull;
    if (s == null || v == null) return const PageScaffold(title: 'Долг', children: []);
    final d = v.debt;
    String m(int x) => Money.format(x, currency: d.currency);
    final repo = ref.read(financeRepositoryProvider);
    return PageScaffold(
      title: d.personName,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'edit') showDebtForm(context, debt: d);
            if (x == 'forgive') await repo.updateDebt(d.copyWith(forgiven: !d.forgiven));
            if (!context.mounted) return;
            if (x == 'delete') {
              final ok = await confirmDelete(context, title: 'Удалить запись о долге?');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deleteDebt(d.id));
                if (context.mounted) context.pop();
              }
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
            PopupMenuItem(value: 'forgive', child: Text(d.forgiven ? 'Вернуть в работу' : 'Списать долг')),
            const PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
      ],
      children: [
        AppCard(
          gradient: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(d.direction == 'owes_me' ? 'Человек должен мне' : 'Я должен человеку',
                      style: Theme.of(context).textTheme.labelMedium)),
              StatusBadge(v.summary.status.label, color: _statusColor(context, v.summary.status)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            MetricTile(label: 'Остаток', value: m(v.summary.remaining), large: true),
            const SizedBox(height: AppSpacing.md),
            ProgressBar(d.amount == 0 ? 1 : v.summary.returned / d.amount),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: MetricTile(label: 'Сумма', value: m(d.amount))),
              Expanded(child: MetricTile(label: 'Возвращено', value: m(v.summary.returned), valueColor: p.positive)),
              Expanded(
                  child: MetricTile(
                      label: 'Вернуть до', value: d.dueDate == null ? 'Без срока' : Dates.numeric(d.dueDate!))),
            ]),
            if (d.comment != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(d.comment!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        if (v.summary.remaining > 0)
          FilledButton(onPressed: () => _repay(context, ref, s, v), child: const Text('Записать возврат')),
        const SectionHeader('История возвратов'),
        if (v.payments.isEmpty)
          const EmptyState(icon: CupertinoIcons.clock, title: 'Возвратов пока нет')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final pay in v.payments)
                ListRow(
                  title: Dates.numeric(pay.date),
                  subtitle: pay.comment,
                  trailing: m(pay.amount),
                  onTap: () async {
                    final ok = await confirmDelete(context, title: 'Удалить возврат?');
                    if (ok && context.mounted) await runGuarded(context, () => repo.deleteDebtPayment(pay.id));
                  },
                ),
            ]),
          ),
      ],
    );
  }

  Future<void> _repay(BuildContext context, WidgetRef ref, FinanceSnapshot s, DebtView v) async {
    final amount = TextEditingController(text: Money.toInput(v.summary.remaining));
    final comment = TextEditingController();
    int? accountId;
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Возврат долга',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  MoneyField(controller: amount, currency: v.debt.currency),
                  formGap,
                  SelectField<int?>(
                    label: v.debt.direction == 'owes_me' ? 'Получено на счёт' : 'Оплачено со счёта',
                    value: accountId,
                    items: {
                      null: 'Не связывать',
                      for (final a in s.accounts.where((a) => !a.archived && a.currency == v.debt.currency))
                        a.id: a.name,
                    },
                    onChanged: (x) => set(() => accountId = x),
                  ),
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
                          () => ref.read(financeRepositoryProvider).addDebtPayment(
                              debtId: v.debt.id,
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
}
