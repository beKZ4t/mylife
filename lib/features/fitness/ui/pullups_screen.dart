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
import 'exercise_screen.dart';

/// Отдельный трекер подтягиваний: повторения по подходам, собственный и
/// дополнительный вес, резинка, сумма повторений.
class PullupsScreen extends ConsumerStatefulWidget {
  const PullupsScreen({super.key});
  @override
  ConsumerState<PullupsScreen> createState() => _PullupsScreenState();
}

class _PullupsScreenState extends ConsumerState<PullupsScreen> {
  int _days = 0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final s = ref.watch(fitnessSnapshotProvider).value;
    final ex = s?.pullupExercise;
    // Все варианты подтягиваний (kind = pullup), объединённо.
    final ids = s?.exercises.where((e) => e.kind == 'pullup').map((e) => e.id).toSet() ?? {};
    final all = <ExerciseSessionStats>[
      for (final id in ids) ...?s?.histories[id]?.sessions,
    ]..sort((a, b) => a.date.compareTo(b.date));
    if (s == null || ex == null) return const PageScaffold(title: 'Подтягивания', children: []);
    final hist = ExerciseHistory(all);
    final shown = _days == 0 ? all : hist.within(_days, DateTime.now());
    return PageScaffold(
      title: 'Подтягивания',
      children: [
        if (all.isEmpty)
          const EmptyState(
            icon: Icons.sports_gymnastics_rounded,
            title: 'Записей пока нет',
            message: 'Добавьте «Подтягивания» в тренировку — здесь появится история и прогресс.',
          )
        else ...[
          AppCard(
            gradient: true,
            child: Column(children: [
              Row(children: [
                Expanded(child: MetricTile(label: 'Рекорд за подход', value: '${hist.bestReps}', large: true)),
                Expanded(child: MetricTile(label: 'Рекорд за тренировку', value: '${hist.bestSessionReps}', large: true)),
              ]),
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(
                    child: MetricTile(
                        label: 'Макс. доп. вес',
                        value: hist.bestWeight == 0 ? '—' : Units.kg(hist.bestWeight))),
                Expanded(child: MetricTile(label: 'Тренировок', value: '${all.length}')),
              ]),
            ]),
          ),
          const SectionHeader('Прогресс: повторений за тренировку'),
          AppCard(
            child: Column(children: [
              Segmented<int>(value: _days, items: analyticsPeriods, onChanged: (v) => setState(() => _days = v)),
              const SizedBox(height: AppSpacing.md),
              TimeLineChart(
                points: [for (final x in shown) SeriesPoint(x.date, x.totalReps.toDouble())],
                minZero: true,
              ),
            ]),
          ),
          const SectionHeader('История'),
          for (final x in all.reversed) ...[
            AppCard(
              onTap: () => context.go('/fitness/workout/${x.sessionId}'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(Dates.long(x.date), style: Theme.of(context).textTheme.titleSmall)),
                  Text('${x.totalReps} повт.', style: TextStyle(color: p.primary, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 6),
                Text(
                  'Подходы: ${x.sets.map((st) => st.reps).join(' · ')}  (${x.sets.length} подх.)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (x.bodyWeight != null) 'Свой вес ${Units.kg(x.bodyWeight!)}',
                    if (x.maxAddedWeight > 0) 'доп. вес до ${Units.kg(x.maxAddedWeight)}',
                    if (x.usedBand)
                      'резинка: ${x.sets.map((st) => st.band).whereType<String>().toSet().join(', ')}'
                    else
                      'без резинки',
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}
