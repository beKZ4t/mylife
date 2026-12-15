import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/charts.dart';
import '../../../../core/widgets/forms.dart';
import '../../../../core/widgets/page.dart';
import '../../../../data/database/app_database.dart';
import '../../domain/fitness_calc.dart';
import '../fitness_forms.dart';
import 'body_zones.dart';

/// Карточка выбранной зоны: текущий и предыдущий размер, изменение, действия.
class ZoneCard extends StatelessWidget {
  const ZoneCard({super.key, required this.zone, required this.measurements});
  final String? zone;

  /// От новых к старым.
  final List<BodyMeasurement> measurements;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final index = BodyZone.indexOf(zone);
    if (index < 0) {
      return AppCard(
        child: Text('Нажмите на часть тела, чтобы увидеть её размер и добавить замер. Модель вращается пальцем.',
            style: t.bodyMedium),
      );
    }
    final field = MeasureField.byKey(zone!);
    final hint = BodyZone.all[index].hint;
    final entries = MeasurementCalc.entries(measurements, field);
    final current = entries.firstOrNull;
    final previous = entries.length > 1 ? entries[1] : null;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(field.label, style: t.headlineSmall),
        const SizedBox(height: 2),
        Text(hint, style: t.bodySmall),
        const SizedBox(height: AppSpacing.lg),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: MetricTile(
              label: 'Текущий размер',
              value: current == null ? '—' : field.withUnit(current.$2),
              caption: current == null ? 'Нет замеров' : Dates.short(current.$1.date),
            ),
          ),
          Expanded(
            child: MetricTile(
              label: 'Предыдущий размер',
              value: previous == null ? '—' : field.withUnit(previous.$2),
              caption: previous == null ? null : Dates.short(previous.$1.date),
            ),
          ),
          Expanded(
            child: MetricTile(
              label: 'Изменение',
              value: previous == null ? '—' : field.signed(current!.$2 - previous.$2),
            ),
          ),
        ]),
        const SizedBox(height: AppSpacing.lg),
        Row(children: [
          Expanded(
            flex: 3,
            child: FilledButton(
              onPressed: () => showFieldForm(context, field, hint: hint),
              child: const Text('Добавить замер', maxLines: 1),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: OutlinedButton(
              onPressed: entries.isEmpty ? null : () => showFieldHistory(context, field, measurements),
              child: const Text('История', maxLines: 1),
            ),
          ),
        ]),
      ]),
    );
  }
}

/// История одного показателя: график и все значения с изменением.
Future<void> showFieldHistory(BuildContext context, MeasureField field, List<BodyMeasurement> measurements) {
  final entries = MeasurementCalc.entries(measurements, field);
  return showFormSheet(
    context,
    title: field.label,
    builder: (ctx) {
      final p = AppPalette.of(ctx);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TimeLineChart(
          points: [for (final e in entries.reversed) SeriesPoint(e.$1.date, e.$2 / field.scale)],
          format: (v) => v.toStringAsFixed(1),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final (i, e) in entries.indexed)
          ListRow(
            title: Dates.long(e.$1.date),
            trailing: field.withUnit(e.$2),
            trailingSub: i + 1 < entries.length ? field.signed(e.$2 - entries[i + 1].$2) : 'Первый замер',
            trailingColor: p.text,
            // Правка открывает весь замер за этот день.
            onTap: () {
              Navigator.pop(ctx);
              showMeasurementForm(context, m: e.$1);
            },
          ),
      ]);
    },
  );
}
