import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/page.dart';
import '../domain/fitness_calc.dart';
import '../providers/fitness_providers.dart';

/// Период аналитики: неделя / месяц / год / всё время.
const analyticsPeriods = {7: 'Неделя', 30: 'Месяц', 365: 'Год', 0: 'Всё'};

class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({super.key, required this.exerciseId});
  final int exerciseId;
  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  int _days = 30;
  String _metric = 'weight';

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final s = ref.watch(fitnessSnapshotProvider).value;
    final ex = s?.exercise(widget.exerciseId);
    if (s == null || ex == null) return const PageScaffold(title: 'Упражнение', children: []);
    final history = s.histories[ex.id];
    final records = s.records.where((r) => r.exerciseId == ex.id).toList();
    final bodyweight = ex.kind != 'strength';
    if (history == null) {
      return PageScaffold(title: ex.name, children: const [
        EmptyState(icon: Icons.fitness_center, title: 'Нет завершённых тренировок с этим упражнением'),
      ]);
    }
    final sessions = _days == 0 ? history.sessions : history.within(_days, DateTime.now());
    final last = history.last!;
    double val(ExerciseSessionStats x) => switch (_metric) {
          'weight' => x.workingWeight / 1000,
          'reps' => x.maxReps.toDouble(),
          'total' => x.totalReps.toDouble(),
          _ => x.volume / 1000,
        };

    return PageScaffold(
      title: ex.name,
      children: [
        AppCard(
          gradient: true,
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: MetricTile(
                      label: 'Последний результат',
                      value: last.bestSet == null
                          ? '—'
                          : '${Units.format(last.bestSet!.weight, 1000)} кг × ${last.bestSet!.reps}',
                      caption: Dates.short(last.date))),
              Expanded(
                  child: MetricTile(
                      label: bodyweight ? 'Макс. повторений' : 'Лучший вес',
                      value: bodyweight ? '${history.bestReps}' : Units.kg(history.bestWeight))),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Рабочий вес', value: Units.kg(last.workingWeight))),
              Expanded(child: MetricTile(label: 'Макс. повторений', value: '${history.bestReps}')),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(
                  child: MetricTile(
                      label: 'Общий объём', value: '${(history.totalVolume / 1000000).toStringAsFixed(2)} т')),
              Expanded(
                  child: MetricTile(
                      label: 'Расчётный 1ПМ',
                      value: bodyweight || last.estimated1Rm == 0 ? '—' : '${last.estimated1Rm.toStringAsFixed(1)} кг')),
            ]),
          ]),
        ),
        const SectionHeader('Прогресс'),
        AppCard(
          child: Column(children: [
            Segmented<int>(value: _days, items: analyticsPeriods, onChanged: (v) => setState(() => _days = v)),
            const SizedBox(height: AppSpacing.sm),
            Segmented<String>(
              value: _metric,
              items: const {'weight': 'Рабочий вес', 'reps': 'Макс. повт.', 'total': 'Повт. всего', 'volume': 'Объём'},
              onChanged: (v) => setState(() => _metric = v),
            ),
            const SizedBox(height: AppSpacing.md),
            TimeLineChart(
              points: [for (final x in sessions) SeriesPoint(x.date, val(x))],
              format: (v) => _metric == 'weight' || _metric == 'volume' ? v.toStringAsFixed(1) : v.round().toString(),
            ),
            Text(
              _metric == 'weight'
                  ? 'кг'
                  : (_metric == 'volume' ? 'кг × повторения, тыс.' : 'повторения'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ]),
        ),
        if (records.isNotEmpty) ...[
          const SectionHeader('Личные рекорды'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final r in records)
                ListRow(
                  leading: Icon(CupertinoIcons.rosette, color: p.warning),
                  title: PersonalRecordCandidate.labels[r.recordType] ?? r.recordType,
                  subtitle: Dates.long(r.achievedAt),
                  trailing: switch (r.recordType) {
                    'max_weight' => Units.kg(r.value),
                    'max_volume_set' => '${Units.format(r.value, 1000)} кг×повт',
                    _ => '${r.value}',
                  },
                ),
            ]),
          ),
        ],
        const SectionHeader('История'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
          child: Column(children: [
            for (final x in history.sessions.reversed)
              ListRow(
                title: Dates.long(x.date),
                subtitle: x.sets
                    .map((st) => st.weight == 0 ? '${st.reps}' : '${Units.format(st.weight, 1000)}×${st.reps}')
                    .join('  '),
                onTap: () => context.go('/fitness/workout/${x.sessionId}'),
              ),
          ]),
        ),
      ],
    );
  }
}
