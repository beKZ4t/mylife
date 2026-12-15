import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/page.dart';
import '../../fitness/domain/fitness_calc.dart';
import '../../fitness/providers/fitness_providers.dart';
import '../../life_score/providers/life_score_providers.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../tasks/domain/task_calc.dart';
import '../../tasks/providers/tasks_providers.dart';

/// Сводная аналитика по всем модулям за последние 6 месяцев / 8 недель.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final today = Dates.today();
    final fitness = ref.watch(fitnessSnapshotProvider).value;
    final tasks = ref.watch(tasksProvider).value ?? const [];
    final history = ref.watch(lifeScoreHistoryProvider).value ?? const [];

    // Тренировки и задачи по неделям.
    final weekBars = <BarItem>[];
    final taskBars = <BarItem>[];
    for (var i = 7; i >= 0; i--) {
      final from = Dates.weekStart(today).subtract(Duration(days: 7 * i));
      final to = from.add(const Duration(days: 7));
      final label = '${from.day}.${from.month}';
      if (fitness != null) {
        weekBars.add(BarItem(label, [WorkoutCalc.countInRange(fitness.sessions, from, to).toDouble()]));
      }
      final done = tasks
          .where((x) => x.completedAt != null && !x.completedAt!.isBefore(from) && x.completedAt!.isBefore(to))
          .length;
      taskBars.add(BarItem(label, [done.toDouble()]));
    }
    final onTime = tasks.where(TasksRepository.doneOnTime).length;
    final doneAll = tasks.where(TaskCalc.isDone).length;

    return PageScaffold(
      title: 'Аналитика',
      children: [
        const SectionHeader('Life Score'),
        AppCard(
          onTap: () => context.go('/life-score'),
          child: TimeLineChart(
            points: [for (final e in history) SeriesPoint(Dates.fromKey(e.dayKey), e.total.toDouble())],
            minZero: true,
          ),
        ),
        const SectionHeader('Тренировки по неделям'),
        AppCard(child: GroupedBarChart(items: weekBars, colors: [p.warning])),
        if (fitness != null && fitness.measurements.any((m) => m.weight != null)) ...[
          const SectionHeader('Вес тела, кг'),
          AppCard(
            child: TimeLineChart(
              points: [
                for (final pt in MeasurementCalc.series(fitness.measurements, MeasureField.all.first))
                  SeriesPoint(pt.$1, pt.$2 / 1000)
              ],
              format: (v) => v.toStringAsFixed(1),
            ),
          ),
        ],
        const SectionHeader('Выполненные задачи'),
        AppCard(
          child: Column(children: [
            GroupedBarChart(items: taskBars, colors: [p.info]),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Expanded(child: MetricTile(label: 'Выполнено всего', value: '$doneAll')),
              Expanded(
                  child: MetricTile(
                      label: 'Вовремя', value: doneAll == 0 ? '—' : '${(onTime * 100 / doneAll).round()}%')),
              Expanded(
                  child: MetricTile(
                      label: 'Просрочено сейчас',
                      value: '${TaskCalc.filter(tasks, TaskFilter.overdue, today).length}')),
            ]),
          ]),
        ),
      ],
    );
  }
}
