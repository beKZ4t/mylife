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
import '../../../core/widgets/icons.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../data/finance_repository.dart';
import '../providers/finance_providers.dart';
import 'finance_forms.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(financeSnapshotProvider);
    return PageScaffold(
      title: 'Счета',
      actions: [
        IconButton(
            icon: const Icon(CupertinoIcons.arrow_right_arrow_left),
            onPressed: () => showTransferForm(context)),
        IconButton(
            icon: const Icon(CupertinoIcons.add), onPressed: () => showAccountForm(context)),
      ],
      children: [
        AsyncView<FinanceSnapshot>(
          value: snap,
          builder: (s) {
            final active = s.accounts.where((a) => !a.archived).toList();
            final archived = s.accounts.where((a) => a.archived).toList();
            if (s.accounts.isEmpty) {
              return EmptyState(
                icon: CupertinoIcons.creditcard,
                title: 'Нет счетов',
                message: 'Добавьте наличные, карту или банковский счёт',
                actionLabel: 'Добавить счёт',
                onAction: () => showAccountForm(context),
              );
            }
            // Группировка по банкам.
            final byBank = <String, List<Account>>{};
            for (final a in active) {
              byBank.putIfAbsent(a.type == 'cash' ? 'Наличные' : (a.bank ?? 'Без банка'), () => []).add(a);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in byBank.entries) ...[
                  SectionHeader(e.key),
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                    child: Column(children: [
                      for (final a in e.value)
                        ListRow(
                          leading: IconBubble(AppIcons.accountType(a.type), size: 36),
                          title: a.name,
                          subtitle: AppIcons.accountTypes[a.type],
                          trailing: Money.format(s.balances[a.id] ?? 0, currency: a.currency),
                          onTap: () => context.go('/finance/accounts/${a.id}'),
                        ),
                    ]),
                  ),
                ],
                if (archived.isNotEmpty) ...[
                  const SectionHeader('Архив'),
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                    child: Column(children: [
                      for (final a in archived)
                        ListRow(
                          title: a.name,
                          trailing: Money.format(s.balances[a.id] ?? 0, currency: a.currency),
                          onTap: () => context.go('/finance/accounts/${a.id}'),
                        ),
                    ]),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({super.key, required this.accountId});
  final int accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final s = ref.watch(financeSnapshotProvider).value;
    final account = s?.account(accountId);
    if (s == null || account == null) {
      return const PageScaffold(title: 'Счёт', children: [SizedBox()]);
    }
    final flows = s.flows.where((f) => f.accountId == accountId).toList();
    final repo = ref.read(financeRepositoryProvider);
    return PageScaffold(
      title: account.name,
      actions: [
        PopupMenuButton<String>(
          onSelected: (v) async {
            if (v == 'edit') showAccountForm(context, account: account);
            if (v == 'archive') {
              await repo.updateAccount(account.copyWith(archived: !account.archived));
            }
            if (v == 'delete') {
              final n = await repo.countAccountOperations(accountId);
              if (!context.mounted) return;
              final ok = await confirmDelete(context,
                  title: 'Удалить счёт «${account.name}»?',
                  message: n == 0
                      ? 'Действие нельзя отменить.'
                      : 'Вместе со счётом будут удалены $n операций и переводов. '
                          'Если хотите сохранить историю — отправьте счёт в архив.');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deleteAccount(accountId));
                if (context.mounted) context.pop();
              }
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
            PopupMenuItem(
                value: 'archive',
                child: Text(account.archived ? 'Вернуть из архива' : 'В архив')),
            const PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
      ],
      children: [
        AppCard(
          gradient: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MetricTile(
                label: [AppIcons.accountTypes[account.type], account.bank]
                    .whereType<String>()
                    .join(' · '),
                value: Money.format(s.balances[accountId] ?? 0, currency: account.currency),
                large: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                  'Начальный баланс: ${Money.format(account.initialBalance, currency: account.currency)} · '
                  'создан ${Dates.numeric(account.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => showTransferForm(context, fromAccountId: accountId),
          icon: const Icon(CupertinoIcons.arrow_right_arrow_left, size: 18),
          label: const Text('Перевести на другой счёт'),
        ),
        const SectionHeader('История операций'),
        if (flows.isEmpty)
          const EmptyState(icon: CupertinoIcons.clock, title: 'Операций пока нет')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final f in flows.take(300))
                ListRow(
                  title: f.title,
                  subtitle: '${Dates.numeric(f.date)} · ${_kindLabel(f.kind)}',
                  trailing: Money.format(f.amount, currency: account.currency, showSign: true),
                  trailingColor: f.amount >= 0 ? p.positive : p.text,
                  onTap: f.kind == 'transfer_in' || f.kind == 'transfer_out'
                      ? () async {
                          final ok = await confirmDelete(context,
                              title: 'Удалить перевод?',
                              message: 'Перевод исчезнет из обоих счетов.');
                          if (ok && context.mounted) {
                            await runGuarded(context, () => repo.deleteTransfer(f.sourceId!));
                          }
                        }
                      : null,
                ),
            ]),
          ),
      ],
    );
  }

  static String _kindLabel(String k) => switch (k) {
        'income' => 'Доход',
        'expense' => 'Расход',
        'transfer_in' => 'Входящий перевод',
        'transfer_out' => 'Исходящий перевод',
        'deposit_topup' => 'На депозит',
        'deposit_withdrawal' => 'С депозита',
        'deposit_interest' => 'Проценты',
        'debt_given' || 'debt_taken' => 'Личный долг',
        'debt_repaid_to_me' || 'debt_repaid_by_me' => 'Возврат долга',
        'invest_buy' || 'invest_sell' => 'Инвестиции',
        'dividend' => 'Дивиденды',
        _ => k,
      };
}
