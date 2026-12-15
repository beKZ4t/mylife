import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../fitness/domain/fitness_calc.dart';
import '../../fitness/providers/fitness_providers.dart';
import '../../fitness/ui/fitness_forms.dart';
import '../../fitness/ui/weight_card.dart';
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
                  const SectionHeader('Вес'),
                  const WeightCard(),
                  const SectionHeader('Фитнес'),
                  const _FitnessCard(),
                  const SectionHeader('Сегодня'),
                  const _TasksCard(),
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
      onTap: () => context.go('/life-score'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          ProgressRing(
            value: total == null ? null : total / 100,
            size: 104,
            stroke: 8,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(total?.toString() ?? '—',
                    style: t.displaySmall?.copyWith(fontSize: 34)),
                Text('из 100', style: t.labelMedium),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LIFE SCORE', style: t.labelSmall),
                const SizedBox(height: 6),
                if (total == null)
                  Text('Недостаточно данных. Добавьте тренировку, вес или задачу.',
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
    final actions = <(IconData, String, VoidCallback)>[
      (Icons.monitor_weight_outlined, 'Вес', () => showFieldForm(context, MeasureField.byKey('weight'))),
      (Icons.straighten_rounded, 'Замер', () => context.go('/fitness/measurements')),
      (Icons.fitness_center_rounded, 'Тренировка', () async {
        final id = await ref.read(fitnessRepositoryProvider).startWorkout();
        if (context.mounted) context.go('/fitness/workout/$id');
      }),
      (CupertinoIcons.square_list, 'Задача', () => showTaskForm(context)),
    ];
    // Четыре главных действия в один ряд, без горизонтальной прокрутки.
    return Row(children: [
      for (var i = 0; i < actions.length; i++) ...[
        if (i > 0) const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            onTap: actions[i].$3,
            child: Column(children: [
              Icon(actions[i].$1, color: p.text, size: 22),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(actions[i].$2,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: p.text),
                    maxLines: 1),
              ),
            ]),
          ),
        ),
      ],
    ]);
  }
}

class _FitnessCard extends ConsumerWidget {
  const _FitnessCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final snap = ref.watch(fitnessSnapshotProvider).value;
    if (snap == null) return const AppCard(child: SizedBox(height: 100));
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
          MetricTile(label: 'Тренировок за неделю', value: '$weekCount'),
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
          const SizedBox(height: AppSpacing.sm),
          // Красный — только если действительно есть просроченные.
          Text(overdue > 0 ? 'Просрочено: $overdue' : 'Без просрочек',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: overdue > 0 ? p.error : p.textSecondary)),
        ],
      ),
    );
  }
}
