import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../../tasks/providers/tasks_providers.dart';
import '../../tasks/ui/tasks_screen.dart';
import '../data/goals_repository.dart';
import '../domain/goal_calc.dart';
import '../providers/goals_providers.dart';

String fmtNum(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll('.', ',');
}

double? parseNum(String? s) {
  if (s == null) return null;
  final t = s.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

IconData _catIcon(String c) => switch (c) {
      'finance' => CupertinoIcons.money_dollar_circle_fill,
      'health' => CupertinoIcons.heart_fill,
      'career' => CupertinoIcons.briefcase_fill,
      'education' => CupertinoIcons.book_fill,
      _ => CupertinoIcons.sparkles,
    };

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});
  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  String _status = 'active';

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider);
    return PageScaffold(
      title: 'Цели',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showGoalForm(context))],
      children: [AsyncView<List<GoalView>>(value: goals, builder: _body)],
    );
  }

  Widget _body(List<GoalView> all) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    if (all.isEmpty) {
      return EmptyState(
        icon: CupertinoIcons.flag,
        title: 'Целей пока нет',
        message: 'Финансы, здоровье, карьера, образование, личное развитие',
        actionLabel: 'Поставить цель',
        onAction: () => showGoalForm(context),
      );
    }
    final list = all.where((g) => g.goal.status == _status).toList();
    final active = all.where((g) => g.goal.status == 'active').map((g) => g.goal);
    final overall = GoalCalc.overallProgress(active);
    final today = Dates.today();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppCard(
        gradient: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: MetricTile(label: 'Активные цели', value: '${active.length}', large: true)),
            Expanded(
                child: MetricTile(
                    label: 'Достигнуто', value: '${all.where((g) => g.goal.status == 'done').length}', large: true)),
          ]),
          const SizedBox(height: AppSpacing.md),
          ProgressBar(overall),
          const SizedBox(height: 6),
          Text('Общий прогресс ${(overall * 100).round()}%', style: t.bodySmall),
        ]),
      ),
      const SizedBox(height: AppSpacing.md),
      Segmented<String>(
        value: _status,
        items: const {'active': 'Активные', 'done': 'Достигнутые', 'archived': 'Архив'},
        onChanged: (v) => setState(() => _status = v),
      ),
      for (final cat in GoalCalc.categories.entries)
        if (list.any((g) => g.goal.category == cat.key)) ...[
          SectionHeader(cat.value),
          for (final g in list.where((g) => g.goal.category == cat.key)) ...[
            AppCard(
              onTap: () => context.go('/more/goals/${g.goal.id}'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  IconBubble(_catIcon(g.goal.category), size: 34),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(g.goal.title, style: t.titleSmall)),
                  Text('${(GoalCalc.progress(g.goal) * 100).round()}%',
                      style: t.titleSmall?.copyWith(color: p.primary)),
                ]),
                const SizedBox(height: AppSpacing.sm),
                ProgressBar(GoalCalc.progress(g.goal)),
                const SizedBox(height: 6),
                Text(
                  [
                    '${fmtNum(g.goal.currentValue)} из ${fmtNum(g.goal.targetValue)}${g.goal.unit == null ? '' : ' ${g.goal.unit}'}',
                    if (g.goal.deadline != null) 'до ${Dates.numeric(g.goal.deadline!)}',
                    if (g.goal.status == 'active' &&
                        (GoalCalc.onTrackRatio(g.goal, today) ?? 1) < 0.9)
                      'отстаёт от графика',
                  ].join(' · '),
                  style: t.bodySmall,
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      if (list.isEmpty)
        const Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Center(child: Text('В этом разделе пусто')),
        ),
    ]);
  }
}

Future<void> showGoalForm(BuildContext context, {Goal? goal}) => showFormSheet(context,
    title: goal == null ? 'Новая цель' : 'Редактировать цель', builder: (_) => _GoalForm(goal: goal));

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({this.goal});
  final Goal? goal;
  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  final _form = GlobalKey<FormState>();
  late final g = widget.goal;
  late final _title = TextEditingController(text: g?.title);
  late final _desc = TextEditingController(text: g?.description);
  late final _start = TextEditingController(text: g == null ? '0' : fmtNum(g!.startValue));
  late final _target = TextEditingController(text: g == null ? '' : fmtNum(g!.targetValue));
  late final _current = TextEditingController(text: g == null ? '' : fmtNum(g!.currentValue));
  late final _unit = TextEditingController(text: g?.unit);
  late String _category = g?.category ?? 'growth';
  late DateTime _startDate = g?.startDate ?? Dates.today();
  late DateTime? _deadline = g?.deadline;

  String? _numV(String? v, {bool required = true}) {
    if (v == null || v.trim().isEmpty) return required ? 'Обязательно' : null;
    return parseNum(v) == null ? 'Число' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Введите название' : null),
        formGap,
        TextFormField(controller: _desc, maxLines: 3, decoration: const InputDecoration(labelText: 'Описание')),
        formGap,
        SelectField<String>(
            label: 'Категория',
            value: _category,
            items: GoalCalc.categories,
            onChanged: (v) => setState(() => _category = v ?? _category)),
        formGap,
        Row(children: [
          Expanded(
              child: TextFormField(
                  controller: _start,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Начальное'),
                  validator: _numV)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: TextFormField(
                  controller: _target,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Целевое'),
                  validator: _numV)),
        ]),
        formGap,
        Row(children: [
          Expanded(
              child: TextFormField(
                  controller: _current,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Текущее'),
                  validator: (v) => _numV(v, required: false))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: TextFormField(
                  controller: _unit, decoration: const InputDecoration(labelText: 'Единица (₸, кг, книг…)'))),
        ]),
        formGap,
        DateField(label: 'Начальная дата', value: _startDate, onChanged: (v) => setState(() => _startDate = v ?? _startDate)),
        formGap,
        DateField(label: 'Дедлайн', value: _deadline, clearable: true, onChanged: (v) => setState(() => _deadline = v)),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(goalsRepositoryProvider);
    final start = parseNum(_start.text)!;
    final target = parseNum(_target.text)!;
    final current = parseNum(_current.text) ?? start;
    String? c(TextEditingController x) => x.text.trim().isEmpty ? null : x.text.trim();
    final ok = await runGuarded(context, () async {
      if (start == target) throw StateError('Начальное и целевое значения совпадают');
      if (g == null) {
        await repo.addGoal(GoalsCompanion.insert(
          title: _title.text.trim(),
          description: Value(c(_desc)),
          category: _category,
          startDate: _startDate,
          deadline: Value(_deadline),
          startValue: Value(start),
          targetValue: target,
          currentValue: Value(current),
          unit: Value(c(_unit)),
          createdAt: DateTime.now(),
        ));
      } else {
        await repo.updateGoal(g!.copyWith(
          title: _title.text.trim(),
          description: Value(c(_desc)),
          category: _category,
          startDate: _startDate,
          deadline: Value(_deadline),
          startValue: start,
          targetValue: target,
          unit: Value(c(_unit)),
        ));
        if (current != g!.currentValue) await repo.logProgress(g!, current, note: 'Изменено вручную');
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});
  final int goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final all = ref.watch(goalsProvider).value;
    final v = all?.where((x) => x.goal.id == goalId).firstOrNull;
    if (v == null) return const PageScaffold(title: 'Цель', children: []);
    final g = v.goal;
    final repo = ref.read(goalsRepositoryProvider);
    final progress = GoalCalc.progress(g);
    final expected = GoalCalc.expectedProgress(g, Dates.today());
    final tasks = (ref.watch(tasksProvider).value ?? const <Task>[]).where((x) => x.goalId == g.id).toList();
    final unit = g.unit == null ? '' : ' ${g.unit}';

    return PageScaffold(
      title: g.title,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'edit') showGoalForm(context, goal: g);
            if (x == 'archive') await repo.setStatus(g.id, g.status == 'archived' ? 'active' : 'archived');
            if (x == 'done') await repo.setStatus(g.id, g.status == 'done' ? 'active' : 'done');
            if (!context.mounted) return;
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: 'Удалить цель?', message: 'История прогресса и этапы будут удалены.');
              if (ok && context.mounted) {
                await repo.deleteGoal(g.id);
                if (context.mounted) context.pop();
              }
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
            PopupMenuItem(value: 'done', child: Text(g.status == 'done' ? 'Вернуть в активные' : 'Отметить достигнутой')),
            PopupMenuItem(value: 'archive', child: Text(g.status == 'archived' ? 'Из архива' : 'В архив')),
            const PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
      ],
      children: [
        AppCard(
          gradient: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${GoalCalc.categories[g.category]} · ${switch (g.status) {
              'done' => 'достигнута',
              'archived' => 'в архиве',
              _ => 'активна',
            }}', style: t.labelMedium),
            const SizedBox(height: AppSpacing.sm),
            Text('${(progress * 100).round()}%', style: t.displaySmall?.copyWith(color: p.primary)),
            const SizedBox(height: AppSpacing.sm),
            ProgressBar(progress, height: 8),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Старт', value: '${fmtNum(g.startValue)}$unit')),
              Expanded(child: MetricTile(label: 'Сейчас', value: '${fmtNum(g.currentValue)}$unit')),
              Expanded(child: MetricTile(label: 'Цель', value: '${fmtNum(g.targetValue)}$unit')),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: MetricTile(label: 'Начало', value: Dates.numeric(g.startDate))),
              Expanded(
                  child: MetricTile(
                      label: 'Дедлайн',
                      value: g.deadline == null ? 'Без срока' : Dates.numeric(g.deadline!),
                      caption: expected == null ? null : 'по графику ${(expected * 100).round()}%',
                      captionColor: expected != null && progress < expected ? p.warning : null)),
            ]),
            if (g.description != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(g.description!, style: t.bodyMedium),
            ],
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        if (g.status != 'archived')
          FilledButton(onPressed: () => _log(context, ref, g), child: const Text('Обновить прогресс')),
        const SectionHeader('История прогресса'),
        AppCard(
          child: Column(children: [
            TimeLineChart(points: [for (final e in v.progress) SeriesPoint(e.date, e.value)], format: fmtNum),
            const SizedBox(height: AppSpacing.sm),
            for (final e in v.progress.reversed.take(20))
              ListRow(
                title: '${fmtNum(e.value)}$unit',
                subtitle: [Dates.numeric(e.date), e.note].whereType<String>().join(' · '),
                onTap: () async {
                  final ok = await confirmDelete(context, title: 'Удалить запись истории?');
                  if (ok) await repo.deleteProgress(e.id);
                },
              ),
          ]),
        ),
        SectionHeader('Этапы', action: 'Добавить', onAction: () => _milestone(context, ref, g)),
        if (v.milestones.isEmpty)
          AppCard(
              onTap: () => _milestone(context, ref, g),
              child: Text('Разбейте цель на этапы', style: TextStyle(color: p.textSecondary)))
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            child: Column(children: [
              for (final m in v.milestones)
                Row(children: [
                  Checkbox(value: m.done, onChanged: (_) => repo.toggleMilestone(m)),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.title,
                          style: t.titleSmall?.copyWith(
                              decoration: m.done ? TextDecoration.lineThrough : null,
                              color: m.done ? p.textSecondary : p.text)),
                      if (m.dueDate != null) Text('до ${Dates.numeric(m.dueDate!)}', style: t.bodySmall),
                    ]),
                  ),
                  IconButton(
                    icon: Icon(CupertinoIcons.delete, size: 18, color: p.textSecondary),
                    onPressed: () async {
                      final ok = await confirmDelete(context, title: 'Удалить этап?');
                      if (ok) await repo.deleteMilestone(m.id);
                    },
                  ),
                ]),
            ]),
          ),
        if (tasks.isNotEmpty) ...[
          const SectionHeader('Задачи по цели'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            child: Column(children: [for (final x in tasks) TaskTile(task: x, key: ValueKey('gt${x.id}'))]),
          ),
        ],
      ],
    );
  }

  Future<void> _log(BuildContext context, WidgetRef ref, Goal g) async {
    final value = TextEditingController(text: fmtNum(g.currentValue));
    final note = TextEditingController();
    var date = DateTime.now();
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Прогресс',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Form(
                key: form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextFormField(
                    controller: value,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Текущее значение', suffixText: g.unit),
                    validator: (v) => parseNum(v) == null ? 'Введите число' : null,
                  ),
                  formGap,
                  TextFormField(controller: note, decoration: const InputDecoration(labelText: 'Заметка')),
                  formGap,
                  DateField(label: 'Дата', value: date, onChanged: (x) => set(() => date = x ?? date)),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      await ref
                          .read(goalsRepositoryProvider)
                          .logProgress(g, parseNum(value.text)!, note: note.text, date: date);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'),
                  ),
                ]),
              ),
            ));
  }

  Future<void> _milestone(BuildContext context, WidgetRef ref, Goal g) async {
    final title = TextEditingController();
    DateTime? due;
    await showFormSheet(context,
        title: 'Новый этап',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextField(controller: title, autofocus: true, decoration: const InputDecoration(labelText: 'Этап')),
                formGap,
                DateField(label: 'Срок', value: due, clearable: true, onChanged: (x) => set(() => due = x)),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () async {
                    final ok = await runGuarded(
                        ctx, () => ref.read(goalsRepositoryProvider).addMilestone(g.id, title.text, due: due));
                    if (ok && ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Добавить'),
                ),
              ]),
            ));
  }
}
