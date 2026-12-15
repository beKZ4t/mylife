import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/page.dart';
import '../domain/fitness_calc.dart';
import '../providers/fitness_providers.dart';
import 'body/zone_card.dart';
import 'fitness_forms.dart';

/// Вес: текущее значение, график за период, ввод и история.
class WeightCard extends ConsumerStatefulWidget {
  const WeightCard({super.key});
  @override
  ConsumerState<WeightCard> createState() => _WeightCardState();
}

class _WeightCardState extends ConsumerState<WeightCard> {
  static const _periods = {30: 'Месяц', 90: '3 месяца', 365: 'Год', 0: 'Всё'};
  int _days = 90;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(fitnessSnapshotProvider).value;
    if (snap == null) return const AppCard(child: SizedBox(height: 300));
    final field = MeasureField.byKey('weight');
    final entries = MeasurementCalc.entries(snap.measurements, field);
    final from = _days == 0 ? null : Dates.today().subtract(Duration(days: _days));
    final shown = MeasurementCalc.series(snap.measurements, field, from: from);
    final change = shown.length < 2 ? null : shown.last.$2 - shown.first.$2;

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entries.isEmpty ? '—' : field.withUnit(entries.first.$2), style: t.displaySmall?.copyWith(fontSize: 34)),
              Text(entries.isEmpty ? 'Записей пока нет' : Dates.relative(entries.first.$1.date), style: t.bodySmall),
            ]),
          ),
          if (change != null)
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(field.signed(change), style: t.titleMedium),
              Text('за период', style: t.bodySmall),
            ]),
        ]),
        if (entries.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Segmented<int>(value: _days, items: _periods, onChanged: (v) => setState(() => _days = v)),
          const SizedBox(height: AppSpacing.lg),
          if (shown.isEmpty)
            SizedBox(
              height: 180,
              child: Center(child: Text('За этот период записей нет', style: TextStyle(color: p.textSecondary))),
            )
          else
            TimeLineChart(
              points: [for (final e in shown) SeriesPoint(e.$1, e.$2 / field.scale)],
              format: (v) => v.toStringAsFixed(1).replaceAll('.', ','),
            ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Row(children: [
          Expanded(
            flex: 3,
            child: FilledButton(
              onPressed: () => showFieldForm(context, field),
              child: const Text('Добавить вес', maxLines: 1),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: OutlinedButton(
              onPressed: entries.isEmpty ? null : () => showFieldHistory(context, field, snap.measurements),
              child: const Text('История', maxLines: 1),
            ),
          ),
        ]),
      ]),
    );
  }
}
