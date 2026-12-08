import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../finance/providers/finance_providers.dart';
import '../../finance/ui/finance_forms.dart';
import '../../fitness/domain/fitness_calc.dart';
import '../../fitness/providers/fitness_providers.dart';
import '../../fitness/ui/fitness_forms.dart';
import '../../goals/domain/goal_calc.dart';
import '../../goals/providers/goals_providers.dart';
import '../../habits/providers/habits_providers.dart';
import '../../habits/ui/habit_widgets.dart';
import '../../life_score/providers/life_score_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../../tasks/domain/task_calc.dart';
import '../../tasks/providers/tasks_providers.dart';
import '../../tasks/ui/task_form.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 5) return 'Доброй ночи';
    if (h < 12) return 'Доброе утро';
    if (h < 18) return 'Добрый день';
    return 'Добрый вечер';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final prefs = ref.watch(prefsValueProvider);
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Dates.weekdayLong(now), style: t.labelMedium),
                            const SizedBox(height: 4),
                            Text(
                              prefs.userName.isEmpty
                                  ? _greeting(now)
                                  : '${_greeting(now)},\n${prefs.userName}',
                              style: t.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.go('/more/settings'),
                        icon: Icon(CupertinoIcons.gear_alt, color: p.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const _LifeScoreCard(),
                  const SizedBox(height: AppSpacing.lg),
                  const _QuickActions(),
                  const SectionHeader('Финансы'),
                  const _FinanceCard(),
                  const SectionHeader('Фитнес'),
                  const _FitnessCard(),
                  const SectionHeader('Привычки'),
                  const _HabitsCard(),
                  const SectionHeader('Цели и задачи'),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _GoalsCard()),
                      SizedBox(width: AppSpacing.md),
                      Expanded(child: _TasksCard()),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LifeScoreCard extends ConsumerWidget {
  const _LifeScoreCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final score = ref.watch(lifeScoreProvider);
    final change = ref.watch(lifeScoreWeeklyChangeProvider);
    final total = score?.total;
    return AppCard(
      gradient: true,
      onTap: () => context.go('/life-score'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          ProgressRing(
            value: total == null ? null : total / 100,
            size: 124,
            stroke: 11,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(total?.toString() ?? '—',
                    style: t.displaySmall?.copyWith(fontSize: 38)),
                Text('из 100', style: t.labelMedium),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LIFE SCORE', style: t.labelSmall?.copyWith(color: p.primary)),
                const SizedBox(height: 6),
                if (total == null)
                  Text('Недостаточно данных. Добавьте тренировку, привычку или операции.',
                      style: t.bodySmall)
                else ...[
                  Text(
                    change == null
                        ? 'Изменение за неделю появится через 7 дней'
                        : '${change >= 0 ? '+' : ''}$change за неделю',
                    style: t.titleSmall?.copyWith(
                        color: change == null
                            ? p.textSecondary
                            : (change >= 0 ? p.positive : p.negative)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final c in score!.components)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(children: [
                        Expanded(child: Text(c.title, style: t.bodySmall)),
                        Text(c.score?.toString() ?? '—',
                            style: t.labelMedium?.copyWith(color: p.text)),
                      ]),
                    ),
                ],
                const SizedBox(height: 6),
                Text('Подробная аналитика →',
                    style: t.labelMedium?.copyWith(color: p.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final actions = <(IconData, String, Color, VoidCallback)>[
      (CupertinoIcons.minus_circle_fill, 'Расход', p.error,
          () => showTransactionForm(context, type: 'expense')),
      (CupertinoIcons.plus_circle_fill, 'Доход', p.primary,
          () => showTransactionForm(context, type: 'income')),
      (Icons.monitor_weight_rounded, 'Вес', p.info, () => showMeasurementForm(context)),
      (Icons.fitness_center_rounded, 'Тренировка', p.warning, () async {
        final id = await ref.read(fitnessRepositoryProvider).startWorkout();
        if (context.mounted) context.go('/fitness/workout/$id');
      }),
      (CupertinoIcons.checkmark_seal_fill, 'Привычка', p.secondary,
          () => showTodayHabitsSheet(context)),
      (CupertinoIcons.square_list_fill, 'Задача', p.violet,
          () => showTaskForm(context)),
    ];
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final a = actions[i];
          return SizedBox(
            width: 88,
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              onTap: a.$4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(a.$1, color: a.$3, size: 26),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(a.$2,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: p.text),
                        maxLines: 1),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FinanceCard extends ConsumerWidget {
  const _FinanceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(financeSnapshotProvider).value;
    if (snap == null) return const AppCard(child: SizedBox(height: 120));
    if (snap.isEmpty) {
      return AppCard(
        onTap: () => context.go('/finance/accounts'),
        child: Row(children: [
          Icon(CupertinoIcons.creditcard, color: p.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
              child: Text('Добавьте первый счёт, чтобы начать учёт финансов',
                  style: t.bodyMedium)),
          Icon(CupertinoIcons.chevron_right, size: 16, color: p.textSecondary),
        ]),
      );
    }
    final month = snap.currentMonth;
    final nw = snap.netWorth;
    return AppCard(
      onTap: () => context.go('/finance'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricTile(
            label: 'Чистый капитал',
            value: Money.format(nw.netWorth),
            large: true,
            caption: nw.excluded.isEmpty
                ? null
                : 'Без ${nw.excluded.length} поз. — не задан курс валюты',
            captionColor: p.warning,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(children: [
            Expanded(
                child: MetricTile(
                    label: 'На банковских счетах', value: Money.format(snap.bankBalanceKzt))),
            Expanded(
                child: MetricTile(
                    label: 'Долги и кредиты',
                    value: Money.format(nw.liabilities),
                    valueColor: nw.liabilities > 0 ? p.negative : null)),
          ]),
          const SizedBox(height: AppSpacing.md),
          Row(children: [
            Expanded(
                child: MetricTile(
                    label: 'Доходы за месяц',
                    value: Money.format(month.income),
                    valueColor: p.positive)),
            Expanded(
                child: MetricTile(
                    label: 'Расходы за месяц',
                    value: Money.format(month.expense),
                    valueColor: p.negative)),
          ]),
        ],
      ),
    );
  }
}

class _FitnessCard extends ConsumerWidget {
  const _FitnessCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final snap = ref.watch(fitnessSnapshotProvider).value;
    if (snap == null) return const AppCard(child: SizedBox(height: 100));
    final (weight, delta) = MeasurementCalc.latestWithChange(
        snap.measurements, MeasureField.all.first);
    final last = snap.lastFinished;
    final weekStart = Dates.weekStart(DateTime.now());
    final weekCount = WorkoutCalc.countInRange(
        snap.sessions, weekStart, weekStart.add(const Duration(days: 7)));
    final active = snap.activeSession;
    return AppCard(
      onTap: () => context.go(active != null ? '/fitness/workout/${active.id}' : '/fitness'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (active != null) ...[
            Row(children: [
              Icon(Icons.timer_outlined, color: p.primary, size: 18),
              const SizedBox(width: 6),
              Text('Идёт тренировка: ${active.title}',
                  style: TextStyle(color: p.primary, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: AppSpacing.md),
          ],
          Row(children: [
            Expanded(
              child: MetricTile(
                label: 'Последний вес',
                value: weight == null ? '—' : Units.kg(weight),
                caption: delta == null
                    ? null
                    : '${delta > 0 ? '+' : ''}${Units.format(delta, 1000)} кг',
              ),
            ),
            Expanded(
              child: MetricTile(
                label: 'Тренировок за неделю',
                value: '$weekCount',
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.md),
          MetricTile(
            label: 'Последняя тренировка',
            value: last == null ? 'Ещё не было' : last.title,
            caption: last == null ? null : Dates.relative(last.startedAt),
          ),
        ],
      ),
    );
  }
}

class _HabitsCard extends ConsumerWidget {
  const _HabitsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final snap = ref.watch(habitsSnapshotProvider).value;
    if (snap == null) return const AppCard(child: SizedBox(height: 80));
    if (snap.active.isEmpty) {
      return AppCard(
        onTap: () => context.go('/habits'),
        child: Text('Привычек пока нет — создайте первую',
            style: TextStyle(color: p.textSecondary)),
      );
    }
    final today = Dates.today();
    final (done, total) = snap.todayProgress(today);
    return AppCard(
      onTap: () => showTodayHabitsSheet(context),
      child: Row(
        children: [
          ProgressRing(
            value: total == 0 ? 0 : done / total,
            size: 64,
            stroke: 7,
            center: Text(total == 0 ? '—' : '${(done / total * 100).round()}%',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MetricTile(label: 'Выполнено сегодня', value: '$done из $total'),
                const SizedBox(height: 4),
                Text('Лучшая текущая серия: ${snap.bestCurrentStreak} дн.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(CupertinoIcons.chevron_right, size: 16, color: p.textSecondary),
        ],
      ),
    );
  }
}

class _GoalsCard extends ConsumerWidget {
  const _GoalsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider).value ?? const [];
    final active = goals.where((g) => g.goal.status == 'active').toList();
    final progress = GoalCalc.overallProgress(active.map((g) => g.goal));
    return AppCard(
      onTap: () => context.go('/more/goals'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricTile(label: 'Активные цели', value: '${active.length}'),
          const SizedBox(height: AppSpacing.md),
          ProgressBar(active.isEmpty ? 0 : progress),
          const SizedBox(height: 6),
          Text(active.isEmpty ? 'Нет целей' : 'Общий прогресс ${(progress * 100).round()}%',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TasksCard extends ConsumerWidget {
  const _TasksCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final tasks = ref.watch(tasksProvider).value ?? const [];
    final today = Dates.today();
    final todayCount = TaskCalc.filter(tasks, TaskFilter.today, today).length;
    final overdue = TaskCalc.filter(tasks, TaskFilter.overdue, today).length;
    return AppCard(
      onTap: () => context.go('/more/tasks'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricTile(label: 'Задачи на сегодня', value: '$todayCount'),
          const SizedBox(height: AppSpacing.md),
          Row(children: [
            Icon(CupertinoIcons.exclamationmark_circle,
                size: 16, color: overdue > 0 ? p.error : p.textSecondary),
            const SizedBox(width: 6),
            Text('Просрочено: $overdue',
                style: TextStyle(
                    color: overdue > 0 ? p.error : p.textSecondary, fontSize: 12)),
          ]),
        ],
      ),
    );
  }
}
