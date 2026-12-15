import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/database/app_database.dart';
import '../domain/fitness_calc.dart';
import '../providers/fitness_providers.dart';

Future<void> showMeasurementForm(BuildContext context, {BodyMeasurement? m}) => showFormSheet(context,
    title: m == null ? 'Новый замер' : 'Редактировать замер', builder: (_) => _MeasurementForm(m: m));

/// Быстрый ввод одного показателя: веса или зоны 3D-модели.
Future<void> showFieldForm(BuildContext context, MeasureField field, {String? hint}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
          child: _FieldForm(field, hint),
        ),
      ),
    );

class _FieldForm extends ConsumerStatefulWidget {
  const _FieldForm(this.field, this.hint);
  final MeasureField field;
  final String? hint;
  @override
  ConsumerState<_FieldForm> createState() => _FieldFormState();
}

class _FieldFormState extends ConsumerState<_FieldForm> {
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();
  DateTime _date = Dates.today();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final f = widget.field;
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(f.label, style: t.headlineSmall),
        if (widget.hint != null) ...[
          const SizedBox(height: 4),
          Text(widget.hint!, style: t.bodySmall),
        ],
        const SizedBox(height: AppSpacing.lg),
        NumberField(
          controller: _value,
          label: f.key == 'weight' ? 'Вес' : 'Размер',
          suffix: f.unit,
          autofocus: true,
          validator: (v) {
            final x = Units.parse(v, f.scale);
            if (x == null || x <= 0) return 'Введите число, например 82,5';
            if (x > 300 * f.scale) return 'Проверьте значение: больше 300 ${f.unit}';
            return null;
          },
        ),
        formGap,
        DateField(label: 'Дата измерения', value: _date, onChanged: (v) => setState(() => _date = v ?? _date)),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await runGuarded(
        context,
        () => ref
            .read(fitnessRepositoryProvider)
            .saveField(widget.field.key, Units.parse(_value.text, widget.field.scale)!, _date));
    if (ok && mounted) Navigator.pop(context);
  }
}

class _MeasurementForm extends ConsumerStatefulWidget {
  const _MeasurementForm({this.m});
  final BodyMeasurement? m;
  @override
  ConsumerState<_MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends ConsumerState<_MeasurementForm> {
  final _form = GlobalKey<FormState>();
  late DateTime _date = widget.m?.date ?? DateTime.now();
  late final _comment = TextEditingController(text: widget.m?.comment);
  late final Map<String, TextEditingController> _c = {
    for (final f in MeasureField.all)
      f.key: TextEditingController(
          text: widget.m == null || f.read(widget.m!) == null ? '' : f.format(f.read(widget.m!)!)),
  };
  final _photos = <XFile>[];

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DateField(label: 'Дата измерения', value: _date, onChanged: (v) => setState(() => _date = v ?? _date)),
        formGap,
        Text('Все показатели необязательные — заполните то, что измерили.',
            style: Theme.of(context).textTheme.bodySmall),
        formGap,
        for (var i = 0; i < MeasureField.all.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(children: [
              Expanded(child: _field(MeasureField.all[i])),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                  child: i + 1 < MeasureField.all.length
                      ? _field(MeasureField.all[i + 1])
                      : const SizedBox()),
            ]),
          ),
        TextFormField(controller: _comment, decoration: const InputDecoration(labelText: 'Комментарий')),
        formGap,
        if (widget.m == null)
          OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(_photos.isEmpty ? 'Добавить фото прогресса' : 'Фото: ${_photos.length}'),
          ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Widget _field(MeasureField f) => NumberField(
        controller: _c[f.key]!,
        label: f.label,
        suffix: f.unit,
        validator: (v) {
          if (v == null || v.trim().isEmpty) return null;
          final x = Units.parse(v, f.scale);
          if (x == null || x <= 0) return 'Неверно';
          return null;
        },
      );

  Future<void> _pickPhoto() async {
    final src = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Камера'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Галерея'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
        ]),
      ),
    );
    if (src == null) return;
    final x = await ImagePicker().pickImage(source: src, maxWidth: 1600, imageQuality: 85);
    if (x != null) setState(() => _photos.add(x));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    int? v(String k) {
      final f = MeasureField.all.firstWhere((e) => e.key == k);
      return Units.parse(_c[k]!.text, f.scale);
    }

    final comp = BodyMeasurementsCompanion(
      id: widget.m == null ? const Value.absent() : Value(widget.m!.id),
      date: Value(_date),
      weight: Value(v('weight')),
      chest: Value(v('chest')),
      waist: Value(v('waist')),
      belly: Value(v('belly')),
      shoulders: Value(v('shoulders')),
      armRight: Value(v('armRight')),
      armLeft: Value(v('armLeft')),
      hips: Value(v('hips')),
      legRight: Value(v('legRight')),
      legLeft: Value(v('legLeft')),
      // Старые общие значения уже разложены по сторонам в полях формы.
      forearm: const Value(null),
      calves: const Value(null),
      neck: Value(v('neck')),
      lowerBelly: Value(v('lowerBelly')),
      forearmLeft: Value(v('forearmLeft')),
      forearmRight: Value(v('forearmRight')),
      calfLeft: Value(v('calfLeft')),
      calfRight: Value(v('calfRight')),
      back: Value(v('back')),
      backWidth: Value(v('backWidth')),
      triceps: Value(v('triceps')),
      glutes: Value(v('glutes')),
      hamstring: Value(v('hamstring')),
      comment: Value(_comment.text.trim().isEmpty ? null : _comment.text.trim()),
    );
    final repo = ref.read(fitnessRepositoryProvider);
    final ok = await runGuarded(context, () async {
      final id = await repo.saveMeasurement(comp);
      for (final ph in _photos) {
        await repo.addPhoto(ph, measurementId: id, date: _date);
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}
