import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/database/app_database.dart';
import '../../goals/providers/goals_providers.dart';
import '../../notifications/notification_providers.dart';
import '../../notifications/notification_service.dart';
import '../domain/task_calc.dart';
import '../providers/tasks_providers.dart';

Future<void> showTaskForm(BuildContext context, {Task? task, DateTime? due}) => showFormSheet(context,
    title: task == null ? 'Новая задача' : 'Редактировать задачу', builder: (_) => _TaskForm(task: task, due: due));

class _TaskForm extends ConsumerStatefulWidget {
  const _TaskForm({this.task, this.due});
  final Task? task;
  final DateTime? due;
  @override
  ConsumerState<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<_TaskForm> {
  final _form = GlobalKey<FormState>();
  late final t = widget.task;
  late final _title = TextEditingController(text: t?.title);
  late final _notes = TextEditingController(text: t?.notes);
  late final _category = TextEditingController(text: t?.category);
  late DateTime? _due = t?.dueDate ?? widget.due ?? DateTime.now();
  late int _priority = t?.priority ?? 0;
  late DateTime? _reminder = t?.reminderAt;
  late int? _goalId = t?.goalId;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final cats = tasks.map((e) => e.category).whereType<String>().toSet().toList()..sort();
    final goals = (ref.watch(goalsProvider).value ?? const []).where((g) => g.goal.status == 'active');
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(
          controller: _title,
          autofocus: t == null,
          decoration: const InputDecoration(labelText: 'Название'),
          validator: (v) => v == null || v.trim().isEmpty ? 'Введите название' : null,
        ),
        formGap,
        TextFormField(controller: _notes, maxLines: 3, decoration: const InputDecoration(labelText: 'Заметки')),
        formGap,
        DateField(label: 'Дедлайн', value: _due, clearable: true, onChanged: (v) => setState(() => _due = v)),
        formGap,
        Text('Приоритет', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<int>(
          segments: [
            for (var i = 0; i < TaskCalc.priorities.length; i++)
              ButtonSegment(value: i, label: Text(i == 0 ? 'Нет' : TaskCalc.priorities[i])),
          ],
          selected: {_priority},
          onSelectionChanged: (s) => setState(() => _priority = s.first),
        ),
        formGap,
        SuggestField(
            controller: _category,
            label: 'Категория',
            suggestions: cats.isEmpty ? const ['Работа', 'Дом', 'Личное', 'Учёба'] : cats),
        if (goals.isNotEmpty) ...[
          formGap,
          SelectField<int?>(
            label: 'Связанная цель',
            value: _goalId,
            items: {null: 'Без цели', for (final g in goals) g.goal.id: g.goal.title},
            onChanged: (v) => setState(() => _goalId = v),
          ),
        ],
        // В веб-версии нет локальных уведомлений по расписанию.
        if (!kIsWeb) ...[
        formGap,
        DateField(
          label: 'Напоминание',
          value: _reminder,
          withTime: true,
          clearable: true,
          onChanged: (v) => setState(() => _reminder = v),
        ),
        ],
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(tasksRepositoryProvider);
    String? c(TextEditingController x) => x.text.trim().isEmpty ? null : x.text.trim();
    final ok = await runGuarded(context, () async {
      if (t == null) {
        await repo.addTask(
          title: _title.text,
          notes: _notes.text,
          dueDate: _due,
          priority: _priority,
          category: _category.text,
          reminderAt: _reminder,
          goalId: _goalId,
        );
      } else {
        await repo.updateTask(t!.copyWith(
          title: _title.text.trim(),
          notes: Value(c(_notes)),
          dueDate: Value(_due),
          priority: _priority,
          category: Value(c(_category)),
          reminderAt: Value(_reminder),
          goalId: Value(_goalId),
        ));
      }
    });
    if (!ok || !mounted) return;
    var enabled = true;
    if (_reminder != null && !kIsWeb) enabled = await enableNotifications(ref, NotifKeys.tasks);
    if (!mounted) return;
    if (!enabled) {
      showSnack(context, 'Задача сохранена, но уведомления не разрешены в настройках iOS', error: true);
    }
    Navigator.pop(context);
  }
}
