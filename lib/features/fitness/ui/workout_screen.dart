import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../data/fitness_repository.dart';
import '../domain/fitness_calc.dart';
import '../providers/fitness_providers.dart';

const workoutTypes = {
  'strength': 'Силовая',
  'cardio': 'Кардио',
  'functional': 'Функциональная',
  'stretching': 'Растяжка',
  'other': 'Другое',
};

class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key, required this.sessionId});
  final int sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(workoutDetailProvider(sessionId));
    return detail.when(
      loading: () => const Scaffold(body: Center(child: CupertinoActivityIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (d) => d == null
          ? const PageScaffold(title: 'Тренировка', children: [Text('Тренировка удалена')])
          : _WorkoutView(detail: d),
    );
  }
}

class _WorkoutView extends ConsumerWidget {
  const _WorkoutView({required this.detail});
  final WorkoutDetail detail;

  bool get active => detail.session.finishedAt == null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final s = detail.session;
    final repo = ref.read(fitnessRepositoryProvider);
    return PageScaffold(
      title: active ? 'Тренировка' : s.title,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'rename') _rename(context, ref);
            if (x == 'repeat') {
              await runGuarded(context, () async {
                final id = await repo.repeatWorkout(s.id);
                if (context.mounted) context.go('/fitness/workout/$id');
              });
            }
            if (!context.mounted) return;
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: active ? 'Отменить тренировку?' : 'Удалить тренировку?',
                  message: 'Все подходы будут удалены, рекорды пересчитаны.');
              if (ok && context.mounted) {
                await runGuarded(context, () => repo.deleteWorkout(s.id));
                if (context.mounted) context.go('/fitness');
              }
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'rename', child: Text('Название, тип, длительность')),
            if (!active) const PopupMenuItem(value: 'repeat', child: Text('Повторить тренировку')),
            PopupMenuItem(value: 'delete', child: Text(active ? 'Отменить' : 'Удалить')),
          ],
        ),
      ],
      children: [
        AppCard(
          gradient: active,
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.title, style: Theme.of(context).textTheme.titleMedium),
                Text('${workoutTypes[s.type] ?? s.type} · ${Dates.long(s.startedAt)}',
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            if (active)
              _Timer(start: s.startedAt)
            else
              Text(s.durationSec == null ? '' : Dates.duration(Duration(seconds: s.durationSec!)),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: p.primary)),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: _stat(context, 'Упражнений', '${detail.exercises.length}')),
          Expanded(child: _stat(context, 'Подходов', '${detail.totalSets}')),
          Expanded(child: _stat(context, 'Объём', '${(detail.totalVolume / 1000000).toStringAsFixed(1)} т')),
        ]),
        for (final ex in detail.exercises) ...[
          const SizedBox(height: AppSpacing.md),
          _ExerciseCard(view: ex, key: ValueKey('wex${ex.entry.id}')),
        ],
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => _addExercise(context, ref),
          icon: const Icon(CupertinoIcons.add),
          label: const Text('Добавить упражнение'),
        ),
        if (active) ...[
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: () => _finish(context, ref),
            child: const Text('Завершить тренировку'),
          ),
          const SizedBox(height: 4),
          Text('Подходы без повторений при завершении не сохраняются.',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }

  Widget _stat(BuildContext context, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AppCard(padding: const EdgeInsets.all(AppSpacing.md), child: MetricTile(label: label, value: value)),
      );

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final hasReps = detail.exercises.any((e) => e.sets.any((s) => s.reps > 0));
    if (!hasReps) {
      final ok = await confirmDelete(context,
          title: 'Нет выполненных подходов',
          message: 'Тренировка будет сохранена пустой. Продолжить?',
          action: 'Завершить');
      if (!ok) return;
    }
    if (!context.mounted) return;
    await runGuarded(context, () async {
      final records = await ref.read(fitnessRepositoryProvider).finishWorkout(detail.session.id);
      if (!context.mounted) return;
      HapticFeedback.mediumImpact();
      showSnack(
          context,
          records.isEmpty
              ? 'Тренировка сохранена'
              : 'Новые рекорды: ${records.map((r) => '${r.$1.name} — ${PersonalRecordCandidate.labels[r.$2.type]}').join('; ')}');
      context.go('/fitness');
    });
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final s = detail.session;
    final title = TextEditingController(text: s.title);
    final minutes = TextEditingController(text: s.durationSec == null ? '' : (s.durationSec! ~/ 60).toString());
    var type = s.type;
    var date = s.startedAt;
    await showFormSheet(context,
        title: 'Тренировка',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Название')),
                formGap,
                SelectField<String>(
                    label: 'Тип тренировки',
                    value: type,
                    items: workoutTypes,
                    onChanged: (v) => set(() => type = v ?? type)),
                formGap,
                DateField(label: 'Дата и время', value: date, withTime: true, onChanged: (v) => set(() => date = v ?? date)),
                if (!active) ...[
                  formGap,
                  NumberField(controller: minutes, label: 'Продолжительность', suffix: 'мин', decimal: false),
                ],
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () async {
                    final m = int.tryParse(minutes.text);
                    await ref.read(fitnessRepositoryProvider).updateSession(s.copyWith(
                          title: title.text.trim().isEmpty ? 'Тренировка' : title.text.trim(),
                          type: type,
                          startedAt: date,
                          durationSec: Value(active ? s.durationSec : (m == null ? null : m * 60)),
                        ));
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
              ]),
            ));
  }

  Future<void> _addExercise(BuildContext context, WidgetRef ref) async {
    final snap = ref.read(fitnessSnapshotProvider).value;
    if (snap == null) return;
    final repo = ref.read(fitnessRepositoryProvider);
    final lastWeight = snap.measurements.where((m) => m.weight != null).firstOrNull?.weight;
    final chosen = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        builder: (ctx, c) => ListView(
          controller: c,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          children: [
            Text('Упражнение', style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            for (final e in snap.exercises)
              ListRow(
                title: e.name,
                subtitle: [e.muscleGroup, if (e.kind == 'pullup') 'трекер подтягиваний'].whereType<String>().join(' · '),
                onTap: () => Navigator.pop(ctx, e.id),
              ),
            const Divider(),
            ListRow(
              leading: const Icon(CupertinoIcons.add),
              title: 'Другое упражнение…',
              onTap: () => Navigator.pop(ctx, -1),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    var exerciseId = chosen;
    if (chosen == -1) {
      final name = TextEditingController();
      var kind = 'strength';
      final created = await showFormSheet<int>(context,
          title: 'Новое упражнение',
          builder: (ctx) => StatefulBuilder(
                builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextFormField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'Название')),
                  formGap,
                  SelectField<String>(
                      label: 'Тип',
                      value: kind,
                      items: const {
                        'strength': 'С отягощением',
                        'bodyweight': 'Со своим весом',
                        'pullup': 'Подтягивания (вариант)',
                      },
                      onChanged: (v) => set(() => kind = v ?? kind)),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: () async {
                      await runGuarded(ctx, () async {
                        final id = await repo.addExercise(name.text, kind: kind);
                        if (ctx.mounted) Navigator.pop(ctx, id);
                      });
                    },
                    child: const Text('Добавить'),
                  ),
                ]),
              ));
      if (created == null) return;
      exerciseId = created;
    }
    final def = (await ref.read(fitnessRepositoryProvider).loadSnapshot()).exercise(exerciseId);
    await repo.addExerciseToWorkout(detail.session.id, exerciseId,
        bodyWeight: def?.kind == 'pullup' ? lastWeight : null);
  }
}

class _Timer extends StatefulWidget {
  const _Timer({required this.start});
  final DateTime start;
  @override
  State<_Timer> createState() => _TimerState();
}

class _TimerState extends State<_Timer> {
  late final Timer _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = DateTime.now().difference(widget.start);
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return Text(h > 0 ? '$h:$m:$s' : '$m:$s',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppPalette.of(context).primary, fontFeatures: const [FontFeature.tabularFigures()]));
  }
}

class _ExerciseCard extends ConsumerWidget {
  const _ExerciseCard({super.key, required this.view});
  final WorkoutExerciseView view;

  bool get isPullup => view.exercise.kind == 'pullup';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final repo = ref.read(fitnessRepositoryProvider);
    final totalReps = view.sets.fold<int>(0, (a, s) => a + s.reps);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () => context.go('/fitness/exercise/${view.exercise.id}'),
              child: Text(view.exercise.name, style: t.titleSmall),
            ),
          ),
          Text('$totalReps повт.', style: t.bodySmall),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(CupertinoIcons.ellipsis, color: p.textSecondary, size: 18),
            onPressed: () => _menu(context, ref),
          ),
        ]),
        if (isPullup) ...[
          _BodyWeightField(entry: view.entry),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (view.entry.comment != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(view.entry.comment!, style: t.bodySmall),
          ),
        Row(children: [
          const SizedBox(width: 28, child: Text('#', style: TextStyle(fontSize: 11))),
          Expanded(child: Text(isPullup ? 'Доп. вес, кг' : 'Вес, кг', style: t.labelMedium)),
          Expanded(child: Text('Повторы', style: t.labelMedium)),
          Expanded(child: Text(isPullup ? 'Резинка' : 'Отдых, с', style: t.labelMedium)),
          const SizedBox(width: 32),
        ]),
        for (var i = 0; i < view.sets.length; i++)
          _SetRow(index: i, set: view.sets[i], pullup: isPullup, key: ValueKey('set${view.sets[i].id}')),
        TextButton.icon(
          onPressed: () {
            final last = view.sets.isEmpty ? null : view.sets.last;
            repo.addSet(view.entry.id,
                weight: last?.weight ?? 0, reps: 0, restSec: last?.restSec, band: last?.band);
          },
          icon: const Icon(CupertinoIcons.add, size: 16),
          label: const Text('Подход'),
        ),
      ]),
    );
  }

  Future<void> _menu(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(fitnessRepositoryProvider);
    final r = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: const Text('Комментарий'), onTap: () => Navigator.pop(ctx, 'comment')),
          ListTile(
              title: Text('Удалить упражнение', style: TextStyle(color: AppPalette.of(ctx).error)),
              onTap: () => Navigator.pop(ctx, 'delete')),
        ]),
      ),
    );
    if (!context.mounted) return;
    if (r == 'delete') {
      final ok = await confirmDelete(context, title: 'Удалить ${view.exercise.name} из тренировки?');
      if (ok) await repo.removeExerciseFromWorkout(view.entry.id);
    }
    if (r == 'comment' && context.mounted) {
      final c = TextEditingController(text: view.entry.comment);
      await showFormSheet(context,
          title: 'Комментарий',
          builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextField(controller: c, maxLines: 3, autofocus: true),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                    onPressed: () async {
                      await repo.updateWorkoutExercise(view.entry
                          .copyWith(comment: Value(c.text.trim().isEmpty ? null : c.text.trim())));
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить')),
              ]));
    }
  }
}

class _BodyWeightField extends ConsumerStatefulWidget {
  const _BodyWeightField({required this.entry});
  final WorkoutExercise entry;
  @override
  ConsumerState<_BodyWeightField> createState() => _BodyWeightFieldState();
}

class _BodyWeightFieldState extends ConsumerState<_BodyWeightField> {
  late final _c = TextEditingController(
      text: widget.entry.bodyWeight == null ? '' : Units.format(widget.entry.bodyWeight!, 1000));
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(labelText: 'Собственный вес', suffixText: 'кг', isDense: true),
      onChanged: (v) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 600), () {
          ref.read(fitnessRepositoryProvider).updateWorkoutExercise(
              widget.entry.copyWith(bodyWeight: Value(Units.parse(v, 1000))));
        });
      },
    );
  }
}

/// Строка подхода: поля сохраняются автоматически с задержкой.
class _SetRow extends ConsumerStatefulWidget {
  const _SetRow({super.key, required this.index, required this.set, required this.pullup});
  final int index;
  final WorkoutSet set;
  final bool pullup;
  @override
  ConsumerState<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends ConsumerState<_SetRow> {
  late final _w = TextEditingController(text: widget.set.weight == 0 ? '' : Units.format(widget.set.weight, 1000));
  late final _r = TextEditingController(text: widget.set.reps == 0 ? '' : '${widget.set.reps}');
  late final _x = TextEditingController(
      text: widget.pullup ? (widget.set.band ?? '') : (widget.set.restSec?.toString() ?? ''));
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _save);
  }

  Future<void> _save() async {
    final s = widget.set.copyWith(
      weight: Units.parse(_w.text, 1000) ?? 0,
      reps: int.tryParse(_r.text) ?? 0,
      restSec: widget.pullup ? Value(widget.set.restSec) : Value(int.tryParse(_x.text)),
      band: widget.pullup ? Value(_x.text.trim().isEmpty ? null : _x.text.trim()) : Value(widget.set.band),
    );
    await ref.read(fitnessRepositoryProvider).updateSet(s);
  }

  InputDecoration get _dec => const InputDecoration(
      isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10));

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final done = widget.set.reps > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(
          width: 28,
          child: Text('${widget.index + 1}',
              style: TextStyle(color: done ? p.primary : p.textSecondary, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextField(
                controller: _w,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: _dec.copyWith(hintText: '0'),
                onChanged: (_) => _changed()),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextField(
                controller: _r,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _dec.copyWith(hintText: '0'),
                onChanged: (_) => _changed()),
          ),
        ),
        Expanded(
          child: TextField(
              controller: _x,
              keyboardType: widget.pullup ? TextInputType.text : TextInputType.number,
              decoration: _dec.copyWith(hintText: widget.pullup ? 'нет' : '—'),
              onChanged: (_) => _changed()),
        ),
        SizedBox(
          width: 32,
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(CupertinoIcons.minus_circle, size: 18, color: p.textSecondary),
            onPressed: () => ref.read(fitnessRepositoryProvider).deleteSet(widget.set.id),
          ),
        ),
      ]),
    );
  }
}
