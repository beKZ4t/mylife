import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/icons.dart';
import '../../../data/database/app_database.dart';
import '../providers/finance_providers.dart';

// ================================ ACCOUNT ===================================

Future<void> showAccountForm(BuildContext context, {Account? account}) =>
    showFormSheet(context,
        title: account == null ? 'Новый счёт' : 'Редактировать счёт',
        builder: (_) => _AccountForm(account: account));

class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({this.account});
  final Account? account;
  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.account?.name);
  late final _bank = TextEditingController(text: widget.account?.bank);
  late final _balance = TextEditingController(
      text: widget.account == null ? '' : Money.toInput(widget.account!.initialBalance));
  late String _type = widget.account?.type ?? 'card';
  late String _currency = widget.account?.currency ?? 'KZT';
  late DateTime _created = widget.account?.createdAt ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(financeSnapshotProvider).value;
    final banks = {
      ...AppIcons.defaultBanks,
      ...?snap?.accounts.map((a) => a.bank).whereType<String>(),
    }.toList();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Введите название' : null,
          ),
          formGap,
          SelectField<String>(
              label: 'Тип счёта',
              value: _type,
              items: AppIcons.accountTypes,
              onChanged: (v) => setState(() => _type = v ?? 'card')),
          formGap,
          if (_type != 'cash') ...[
            SuggestField(controller: _bank, label: 'Банк', suggestions: banks),
            formGap,
          ],
          SelectField<String>(
              label: 'Валюта',
              value: _currency,
              items: {for (final c in Money.supportedCurrencies) c: '$c ${Money.symbol(c)}'},
              onChanged: (v) => setState(() => _currency = v ?? 'KZT')),
          formGap,
          MoneyField(
              controller: _balance,
              label: 'Начальный баланс',
              currency: _currency,
              required: false,
              allowZero: true),
          const SizedBox(height: 4),
          Text(
            'Начальный баланс учитывается отдельно и не считается доходом.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          formGap,
          DateField(
              label: 'Дата создания',
              value: _created,
              onChanged: (d) => setState(() => _created = d ?? _created)),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(onPressed: _save, child: const Text('Сохранить')),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(financeRepositoryProvider);
    final balance = Money.parse(_balance.text) ?? 0;
    final bank = _type == 'cash' ? null : _bank.text.trim();
    final ok = await runGuarded(context, () async {
      if (widget.account == null) {
        await repo.addAccount(
            name: _name.text,
            bank: bank,
            type: _type,
            currency: _currency,
            initialBalance: balance,
            createdAt: _created);
      } else {
        await repo.updateAccount(widget.account!.copyWith(
          name: _name.text.trim(),
          bank: Value(bank == null || bank.isEmpty ? null : bank),
          type: _type,
          currency: _currency,
          initialBalance: balance,
          createdAt: _created,
        ));
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

// ============================== TRANSACTION =================================

Future<void> showTransactionForm(BuildContext context,
        {String type = 'expense', MoneyTransaction? tx}) =>
    showFormSheet(context,
        title: tx != null
            ? 'Редактировать операцию'
            : (type == 'income' ? 'Новый доход' : 'Новый расход'),
        builder: (_) => _TransactionForm(type: tx?.type ?? type, tx: tx));

class _TransactionForm extends ConsumerStatefulWidget {
  const _TransactionForm({required this.type, this.tx});
  final String type;
  final MoneyTransaction? tx;
  @override
  ConsumerState<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<_TransactionForm> {
  final _form = GlobalKey<FormState>();
  late String _type = widget.type;
  late final _amount =
      TextEditingController(text: widget.tx == null ? '' : Money.toInput(widget.tx!.amount));
  late final _comment = TextEditingController(text: widget.tx?.comment);
  late int? _categoryId = widget.tx?.categoryId;
  late int? _accountId = widget.tx?.accountId;
  late DateTime _date = widget.tx?.date ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final snap = ref.watch(financeSnapshotProvider).value;
    if (snap == null) return const SizedBox(height: 200);
    final accounts = snap.accounts.where((a) => !a.archived).toList();
    if (accounts.isEmpty) {
      return Column(children: [
        Text('Сначала создайте счёт — операции всегда привязаны к счёту.',
            style: TextStyle(color: p.textSecondary)),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
            onPressed: () {
              Navigator.pop(context);
              showAccountForm(context);
            },
            child: const Text('Создать счёт')),
      ]);
    }
    _accountId ??= accounts.first.id;
    final cats = snap.categoriesOf(_type);
    if (_categoryId != null && !cats.any((c) => c.id == _categoryId)) _categoryId = null;
    final currency = snap.accountCurrency(_accountId!);

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.tx == null) ...[
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'expense', label: Text('Расход')),
                ButtonSegment(value: 'income', label: Text('Доход')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _categoryId = null;
              }),
            ),
            formGap,
          ],
          MoneyField(controller: _amount, currency: currency, autofocus: widget.tx == null),
          formGap,
          Text('Категория', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in cats)
                ChoiceChip(
                  avatar: Icon(AppIcons.of(c.icon),
                      size: 16, color: _categoryId == c.id ? p.primary : p.textSecondary),
                  label: Text(c.name),
                  selected: _categoryId == c.id,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _categoryId = c.id),
                ),
            ],
          ),
          formGap,
          SelectField<int>(
            label: 'Счёт',
            value: _accountId,
            items: {
              for (final a in accounts)
                a.id: '${a.name} · ${Money.format(snap.balances[a.id] ?? 0, currency: a.currency)}'
            },
            onChanged: (v) => setState(() => _accountId = v),
          ),
          formGap,
          DateField(
              label: 'Дата',
              value: _date,
              onChanged: (d) => setState(() => _date = d ?? _date)),
          formGap,
          TextFormField(
              controller: _comment,
              decoration: const InputDecoration(labelText: 'Комментарий')),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(onPressed: _save, child: const Text('Сохранить')),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_categoryId == null) {
      showSnack(context, 'Выберите категорию', error: true);
      return;
    }
    final repo = ref.read(financeRepositoryProvider);
    final amount = Money.parse(_amount.text)!;
    final ok = await runGuarded(context, () async {
      if (widget.tx == null) {
        await repo.addTransaction(
            type: _type,
            amount: amount,
            categoryId: _categoryId!,
            accountId: _accountId!,
            date: _date,
            comment: _comment.text);
      } else {
        await repo.updateTransaction(widget.tx!.copyWith(
            amount: amount,
            categoryId: _categoryId!,
            accountId: _accountId!,
            date: _date,
            comment: Value(_comment.text.trim().isEmpty ? null : _comment.text.trim())));
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

// ================================ TRANSFER ==================================

Future<void> showTransferForm(BuildContext context, {int? fromAccountId}) =>
    showFormSheet(context,
        title: 'Перевод между счетами',
        builder: (_) => _TransferForm(fromAccountId: fromAccountId));

class _TransferForm extends ConsumerStatefulWidget {
  const _TransferForm({this.fromAccountId});
  final int? fromAccountId;
  @override
  ConsumerState<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends ConsumerState<_TransferForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _amountTo = TextEditingController();
  final _comment = TextEditingController();
  late int? _from = widget.fromAccountId;
  int? _to;
  DateTime _date = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(financeSnapshotProvider).value;
    if (snap == null) return const SizedBox(height: 200);
    final accounts = snap.accounts.where((a) => !a.archived).toList();
    if (accounts.length < 2) {
      return const Text('Для перевода нужно минимум два счёта.');
    }
    _from ??= accounts.first.id;
    _to ??= accounts.firstWhere((a) => a.id != _from).id;
    final fromCur = snap.accountCurrency(_from!);
    final toCur = snap.accountCurrency(_to!);
    final items = {
      for (final a in accounts)
        a.id: '${a.name} · ${Money.format(snap.balances[a.id] ?? 0, currency: a.currency)}'
    };
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectField<int>(
              label: 'Откуда', value: _from, items: items, onChanged: (v) => setState(() => _from = v)),
          formGap,
          SelectField<int>(
              label: 'Куда', value: _to, items: items, onChanged: (v) => setState(() => _to = v)),
          formGap,
          MoneyField(controller: _amount, currency: fromCur, label: 'Сумма списания'),
          if (fromCur != toCur) ...[
            formGap,
            MoneyField(controller: _amountTo, currency: toCur, label: 'Сумма зачисления'),
          ],
          formGap,
          DateField(label: 'Дата', value: _date, onChanged: (d) => setState(() => _date = d ?? _date)),
          formGap,
          TextFormField(
              controller: _comment,
              decoration: const InputDecoration(labelText: 'Комментарий')),
          const SizedBox(height: 4),
          Text('Перевод между своими счетами не является доходом или расходом.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(onPressed: _save, child: const Text('Перевести')),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await runGuarded(
        context,
        () => ref.read(financeRepositoryProvider).addTransfer(
              fromAccountId: _from!,
              toAccountId: _to!,
              amount: Money.parse(_amount.text)!,
              amountTo: Money.parse(_amountTo.text),
              date: _date,
              comment: _comment.text,
            ));
    if (ok && mounted) Navigator.pop(context);
  }
}
