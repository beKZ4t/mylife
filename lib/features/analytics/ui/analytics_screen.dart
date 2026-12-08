import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/page.dart';
import '../../finance/providers/finance_providers.dart';
import '../../fitness/domain/fitness_calc.dart';
import '../../fitness/providers/fitness_providers.dart';
import '../../habits/domain/habit_calc.dart';
import '../../habits/providers/habits_providers.dart';
import '../../life_score/providers/life_score_providers.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../tasks/domain/task_calc.dart';
import '../../tasks/providers/tasks_providers.dart';

String _k(double v) => v.abs() >= 1000000
    ? '${(v / 1000000).toStringAsFixed(1)}м'
    : (v.abs() >= 1000 ? '${(v / 1000).round()}к' : v.round().toString());

/// Сводная аналитика по всем модулям за последние 6 месяцев / 8 недель.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final today = Dates.today();
    final finance = ref.watch(financeSnapshotProvider).value;
    final fitness = ref.watch(fitnessSnapshotProvider).value;
    final habits = ref.watch(habitsSnapshotProvider).value;
    final tasks = ref.watch(tasksProvider).value ?? const [];
    final history = ref.watch(lifeScoreHistoryProvider).value ?? const [];
    final nwHistory = ref.watch(netWorthHistoryProvider).value ?? const [];

    // Финансы по месяцам.
    final months = <BarItem>[];
    final savingsRates = <double>[];
    if (finance != null) {
      for (var i = 5; i >= 0; i--) {
        final m = DateTime(today.year, today.month - i);
        final cf = finance.cashFlow(m, Dates.nextMonthStart(m));
        months.add(BarItem(Dates.short(m).split(' ').last, [cf.income / Money.scale, cf.expense / Money.scale]));
        if (cf.savingsRate != null) savingsRates.add(cf.savingsRate!);
      }
    }

    // Тренировки и привычки по неделям.
    final weekBars = <BarItem>[];
    final habitBars = <BarItem>[];
    final taskBars = <BarItem>[];
    for (var i = 7; i >= 0; i--) {
      final from = Dates.weekStart(today).subtract(Duration(days: 7 * i));
      final to = from.add(const Duration(days: 7));
      final label = '${from.day}.${from.month}';
      if (fitness != null) {
        weekBars.add(BarItem(label, [WorkoutCalc.countInRange(fitness.sessions, from, to).toDouble()]));
      }
      if (habits != null) {
        var d = 0, s = 0;
        final end = to.subtract(const Duration(days: 1));
        for (final h in habits.active) {
          final r = HabitCalc.completion(h.habit, h.doneKeys, from, end.isAfter(today) ? today : end);
          d += r.$1;
          s += r.$2;
        }
        habitBars.add(BarItem(label, [s == 0 ? 0 : d * 100 / s]));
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
        const SectionHeader('Финансы: доходы и расходы'),
        AppCard(
          child: Column(children: [
            GroupedBarChart(items: months, colors: [p.positive, p.negative], format: _k),
            const SizedBox(height: AppSpacing.sm),
            ChartLegend([('Доходы', p.positive, null), ('Расходы', p.negative, null)]),
            const SizedBox(height: AppSpacing.sm),
            Text(
              savingsRates.isEmpty
                  ? 'Средняя норма сбережений появится после первых доходов'
                  : 'Средняя норма сбережений: ${(savingsRates.reduce((a, b) => a + b) / savingsRates.length * 100).round()}%',
              style: t.bodySmall,
            ),
          ]),
        ),
        const SectionHeader('Чистый капитал'),
        AppCard(
          child: TimeLineChart(
            points: [
              for (final h in nwHistory) SeriesPoint(DateTime(h.month ~/ 100, h.month % 100), h.netWorth / Money.scale)
            ],
            format: _k,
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
        const SectionHeader('Выполнение привычек, %'),
        AppCard(child: GroupedBarChart(items: habitBars, colors: [p.primary])),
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
