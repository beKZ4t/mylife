import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../data/fitness_repository.dart';
import '../domain/fitness_calc.dart';
import '../providers/fitness_providers.dart';
import 'fitness_forms.dart';

class FitnessScreen extends ConsumerWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(fitnessSnapshotProvider);
    return PageScaffold(
      title: 'Фитнес',
      largeTitle: true,
      actions: [
        IconButton(
            icon: const Icon(Icons.monitor_weight_outlined),
            tooltip: 'Замер',
            onPressed: () => showMeasurementForm(context)),
      ],
      children: [AsyncView<FitnessSnapshot>(value: snap, builder: (s) => _Body(s))],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(this.s);
  final FitnessSnapshot s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final repo = ref.read(fitnessRepositoryProvider);
    final active = s.activeSession;
    final last = s.lastFinished;
    final now = DateTime.now();
    final ws = Dates.weekStart(now);
    final week = WorkoutCalc.countInRange(s.sessions, ws, ws.add(const Duration(days: 7)));
    final month = WorkoutCalc.countInRange(s.sessions, Dates.monthStart(now), Dates.nextMonthStart(now));
    final (weight, delta) = MeasurementCalc.latestWithChange(s.measurements, MeasureField.all.first);

    // Последние рекорды.
    final records = [...s.records]..sort((a, b) => b.achievedAt.compareTo(a.achievedAt));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (active != null)
        AppCard(
          gradient: true,
          onTap: () => context.go('/fitness/workout/${active.id}'),
          child: Row(children: [
            Icon(Icons.timer_outlined, color: p.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Тренировка идёт', style: t.titleSmall?.copyWith(color: p.primary)),
                Text('${active.title} · начата в ${Dates.time(active.startedAt)}', style: t.bodySmall),
              ]),
            ),
            Icon(CupertinoIcons.chevron_right, size: 16, color: p.textSecondary),
          ]),
        )
      else
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () async {
                final id = await repo.startWorkout();
                if (context.mounted) context.go('/fitness/workout/$id');
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Начать тренировку'),
            ),
          ),
          if (last != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await runGuarded(context, () async {
                    final id = await repo.repeatWorkout(last.id);
                    if (context.mounted) context.go('/fitness/workout/$id');
                  });
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Повторить'),
              ),
            ),
          ],
        ]),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        child: Row(children: [
          Expanded(child: MetricTile(label: 'За неделю', value: '$week')),
          Expanded(child: MetricTile(label: 'За месяц', value: '$month')),
          Expanded(child: MetricTile(label: 'Всего', value: '${s.finished.length}')),
        ]),
      ),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        onTap: () => context.go('/fitness/measurements'),
        child: Row(children: [
          Expanded(
            child: MetricTile(
              label: 'Вес',
              value: weight == null ? '—' : Units.kg(weight),
              caption: delta == null ? 'Измерения тела →' : '${delta > 0 ? '+' : ''}${Units.format(delta, 1000)} кг к прошлому',
            ),
          ),
          Expanded(
            child: MetricTile(
              label: 'Последний замер',
              value: s.measurements.isEmpty ? 'Нет' : Dates.relative(s.measurements.first.date),
              caption: '${s.measurements.length} записей',
            ),
          ),
          Icon(CupertinoIcons.chevron_right, size: 16, color: p.textSecondary),
        ]),
      ),
      if (s.pullupExercise != null) ...[
        const SizedBox(height: AppSpacing.md),
        AppCard(
          onTap: () => context.go('/fitness/pullups'),
          child: Row(children: [
            const IconBubble(Icons.sports_gymnastics_rounded),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Трекер подтягиваний', style: t.titleSmall),
                Text(() {
                  final h = s.histories[s.pullupExercise!.id];
                  if (h == null) return 'Нет записей';
                  return 'Рекорд: ${h.bestReps} за подход · ${h.bestSessionReps} за тренировку';
                }(), style: t.bodySmall),
              ]),
            ),
            Icon(CupertinoIcons.chevron_right, size: 16, color: p.textSecondary),
          ]),
        ),
      ],
      if (records.isNotEmpty) ...[
        const SectionHeader('Личные рекорды'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
          child: Column(children: [
            for (final r in records.where((r) => r.recordType == 'max_weight' || r.recordType == 'max_reps').take(6))
              ListRow(
                title: s.exercise(r.exerciseId)?.name ?? '',
                subtitle: '${PersonalRecordCandidate.labels[r.recordType]} · ${Dates.short(r.achievedAt)}',
                trailing: r.recordType == 'max_weight' ? Units.kg(r.value) : '${r.value} повт.',
                onTap: () => context.go('/fitness/exercise/${r.exerciseId}'),
              ),
          ]),
        ),
      ],
      const SectionHeader('Упражнения'),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
        child: Column(children: [
          for (final e in s.exercises.where((e) => s.histories.containsKey(e.id)))
            ListRow(
              title: e.name,
              subtitle: () {
                final h = s.histories[e.id]!;
                final l = h.last!;
                return 'Последний раз ${Dates.short(l.date)} · рабочий вес ${Units.kg(l.workingWeight)}';
              }(),
              onTap: () => context.go('/fitness/exercise/${e.id}'),
            ),
          if (!s.exercises.any((e) => s.histories.containsKey(e.id)))
            const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Text('Аналитика по упражнениям появится после первой тренировки'),
            ),
        ]),
      ),
      const SectionHeader('История тренировок'),
      if (s.finished.isEmpty)
        const EmptyState(icon: Icons.fitness_center, title: 'Тренировок пока нет')
      else
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
          child: Column(children: [
            for (final w in s.finished.take(30))
              ListRow(
                title: w.title,
                subtitle:
                    '${Dates.long(w.startedAt)}${w.durationSec == null ? '' : ' · ${Dates.duration(Duration(seconds: w.durationSec!))}'}',
                onTap: () => context.go('/fitness/workout/${w.id}'),
              ),
          ]),
        ),
    ]);
  }
}
