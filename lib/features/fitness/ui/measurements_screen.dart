import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../data/fitness_repository.dart';
import '../domain/fitness_calc.dart';
import '../providers/fitness_providers.dart';
import 'body/body_view.dart';
import 'body/body_zones.dart';
import 'body/zone_card.dart';
import 'fitness_forms.dart';

class MeasurementsScreen extends ConsumerStatefulWidget {
  const MeasurementsScreen({super.key});
  @override
  ConsumerState<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends ConsumerState<MeasurementsScreen> {
  String _field = 'weight';
  String? _zone;
  final _chip = GlobalKey();

  /// Показывает чип выбранного показателя; страницу при этом не двигает.
  void _revealChip() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _chip.currentContext;
        if (c == null || !c.mounted) return;
        Scrollable.of(c).position.ensureVisible(c.findRenderObject()!,
            alignment: .5, duration: AppDurations.normal, curve: Curves.easeOut);
      });
  int? _aId;
  int? _bId;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(fitnessSnapshotProvider);
    return PageScaffold(
      title: 'Измерения тела',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showMeasurementForm(context))],
      children: [AsyncView<FitnessSnapshot>(value: snap, builder: _body)],
    );
  }

  Widget _body(FitnessSnapshot s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        BodyView(
          selected: _zone,
          // Карточка зоны с кнопками помещается под моделью без прокрутки.
          height: (MediaQuery.sizeOf(context).height * .47).clamp(300, 520),
          measured: {
            for (final f in MeasureField.all)
              if (s.measurements.any((m) => f.read(m) != null)) f.key
          },
          onSelect: (z) => setState(() {
            _zone = z;
            if (z == null) return;
            _field = z;
            _revealChip();
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        ZoneCard(zone: _zone, measurements: s.measurements),
        _details(s),
      ]);

  Widget _details(FitnessSnapshot s) {
    final pal = AppPalette.of(context);
    final list = s.measurements;
    if (list.isEmpty) {
      return const SizedBox.shrink(); // карточка под моделью подсказывает, что делать
    }
    final field = MeasureField.byKey(_field);
    final series = MeasurementCalc.series(list, field);
    final a = list.firstWhere((m) => m.id == _aId, orElse: () => list.first);
    final b = list.length > 1 ? list.firstWhere((m) => m.id == _bId, orElse: () => list[1]) : null;
    final deltas = MeasurementCalc.compare(a, b);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader('График'),
      AppCard(
        child: Column(children: [
          SizedBox(
            height: 36,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final f in MeasureField.all)
                  Padding(
                    key: f.key == _field ? _chip : null,
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(f.label),
                      selected: f.key == _field,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _field = f.key;
                        _zone = BodyZone.indexOf(f.key) < 0 ? null : f.key;
                      }),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TimeLineChart(
            points: [
              for (final pt in series)
                SeriesPoint(pt.$1, pt.$2 / field.scale),
            ],
            format: (v) => v.toStringAsFixed(1),
          ),
        ]),
      ),
      const SectionHeader('Сравнение'),
      AppCard(
        child: Column(children: [
          Row(children: [
            Expanded(
              child: SelectField<int>(
                label: 'Замер',
                value: a.id,
                items: {for (final m in list) m.id: Dates.numeric(m.date)},
                onChanged: (v) => setState(() => _aId = v),
              ),
            ),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8), child: Text('vs')),
            Expanded(
              child: SelectField<int?>(
                label: 'С замером',
                value: b?.id,
                items: {for (final m in list) if (m.id != a.id) m.id: Dates.numeric(m.date)},
                onChanged: (v) => setState(() => _bId = v),
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.md),
          for (final d in deltas)
            if (d.current != null || d.previous != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Expanded(child: Text(d.field.label)),
                  SizedBox(
                      width: 70,
                      child: Text(d.previous == null ? '—' : d.field.format(d.previous!),
                          textAlign: TextAlign.right, style: TextStyle(color: pal.textSecondary))),
                  SizedBox(
                      width: 70,
                      child: Text(d.current == null ? '—' : d.field.format(d.current!),
                          textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
                  SizedBox(
                    width: 70,
                    child: Text(
                      d.delta == null
                          ? ''
                          : '${d.delta! > 0 ? '+' : ''}${d.field.format(d.delta!)}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: d.delta == null || d.delta == 0 ? pal.textSecondary : pal.info, fontSize: 13),
                    ),
                  ),
                ]),
              ),
        ]),
      ),
      if (s.photos.isNotEmpty) ...[
        const SectionHeader('Фото прогресса'),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: s.photos.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, i) {
              final ph = s.photos[i];
              return GestureDetector(
                onLongPress: () => _deletePhoto(ph),
                child: Column(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: _PhotoThumb(ph.fileName),
                  ),
                  const SizedBox(height: 4),
                  Text(Dates.short(ph.date), style: Theme.of(context).textTheme.bodySmall),
                ]),
              );
            },
          ),
        ),
      ],
      const SectionHeader('История'),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
        child: Column(children: [
          for (final m in list)
            ListRow(
              title: Dates.long(m.date),
              subtitle: [
                for (final f in MeasureField.all)
                  if (f.read(m) != null) '${f.label} ${f.format(f.read(m)!)}'
              ].take(4).join(' · '),
              onTap: () => _actions(m),
            ),
        ]),
      ),
    ]);
  }

  Future<void> _deletePhoto(ProgressPhoto ph) async {
    final ok = await confirmDelete(context, title: 'Удалить фото?');
    if (ok && mounted) await ref.read(fitnessRepositoryProvider).deletePhoto(ph);
  }

  Future<void> _actions(BodyMeasurement m) async {
    final r = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: const Text('Редактировать'), onTap: () => Navigator.pop(ctx, 'edit')),
          ListTile(
              title: Text('Удалить', style: TextStyle(color: AppPalette.of(ctx).error)),
              onTap: () => Navigator.pop(ctx, 'delete')),
        ]),
      ),
    );
    if (!mounted) return;
    if (r == 'edit') showMeasurementForm(context, m: m);
    if (r == 'delete') {
      final ok = await confirmDelete(context, title: 'Удалить замер?', message: 'Связанные фото тоже будут удалены.');
      if (ok && mounted) await runGuarded(context, () => ref.read(fitnessRepositoryProvider).deleteMeasurement(m.id));
    }
  }
}

/// Миниатюра фото прогресса (данные из [PhotoStore]).
class _PhotoThumb extends ConsumerStatefulWidget {
  const _PhotoThumb(this.name);
  final String name;
  @override
  ConsumerState<_PhotoThumb> createState() => _PhotoThumbState();
}

class _PhotoThumbState extends ConsumerState<_PhotoThumb> {
  late final Future<Uint8List?> _bytes =
      ref.read(fitnessRepositoryProvider).photos.load(widget.name);

  @override
  Widget build(BuildContext context) {
    final empty = Container(width: 100, height: 128, color: AppPalette.of(context).surface);
    return FutureBuilder<Uint8List?>(
      future: _bytes,
      builder: (_, snap) => snap.data == null
          ? empty
          : Image.memory(snap.data!, width: 100, height: 128, fit: BoxFit.cover, cacheWidth: 300),
    );
  }
}
