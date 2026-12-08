import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../domain/task_calc.dart';
import '../providers/tasks_providers.dart';
import 'task_form.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});
  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  TaskFilter _filter = TaskFilter.today;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    return PageScaffold(
      title: 'Задачи',
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showTaskForm(context))],
      children: [
        AsyncView<List<Task>>(value: tasks, builder: _body),
      ],
    );
  }

  Widget _body(List<Task> all) {
    final today = Dates.today();
    final list = TaskCalc.filter(all, _filter, today);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 38,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final f in TaskFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  showCheckmark: false,
                  label: Text('${f.label} · ${TaskCalc.filter(all, f, today).length}'),
                  selected: f == _filter,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      if (list.isEmpty)
        EmptyState(
          icon: CupertinoIcons.square_list,
          title: _filter == TaskFilter.overdue ? 'Просроченных задач нет' : 'Задач нет',
          actionLabel: _filter == TaskFilter.done || _filter == TaskFilter.overdue ? null : 'Добавить задачу',
          onAction: () => showTaskForm(context,
              due: _filter == TaskFilter.tomorrow ? today.add(const Duration(days: 1)) : today),
        )
      else
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
          child: Column(children: [for (final t in list) TaskTile(task: t, key: ValueKey('task${t.id}'))]),
        ),
    ]);
  }
}

/// Строка задачи: отметка выполнения, свайп для удаления, нажатие — редактирование.
class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task});
  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final done = TaskCalc.isDone(task);
    final overdue = TaskCalc.isOverdue(task, Dates.today());
    final prioColor = switch (task.priority) {
      3 => p.error,
      2 => p.warning,
      1 => p.info,
      _ => p.divider,
    };
    final repo = ref.read(tasksRepositoryProvider);
    return Dismissible(
      key: ValueKey('dismiss${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: p.error.withValues(alpha: 0.2),
        child: Icon(CupertinoIcons.delete, color: p.error),
      ),
      confirmDismiss: (_) => confirmDelete(context, title: 'Удалить задачу «${task.title}»?'),
      onDismissed: (_) => repo.deleteTask(task.id),
      child: InkWell(
        onTap: () => showTaskForm(context, task: task),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                repo.setDone(task, !done);
              },
              // Видимый кружок 26, зона нажатия 44×44 (норма iOS).
              child: Semantics(
                checked: done,
                label: done ? 'Отметить невыполненной' : 'Отметить выполненной',
                child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                child: AnimatedContainer(
                duration: AppDurations.fast,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? p.primary : Colors.transparent,
                  border: Border.all(color: done ? p.primary : prioColor, width: 2),
                ),
                child: done ? Icon(Icons.check_rounded, size: 16, color: p.onPrimary) : null,
              ),
              ),
              ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(task.title,
                    style: t.titleSmall?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? p.textSecondary : p.text)),
                if (task.dueDate != null || task.category != null || task.reminderAt != null)
                  Text(
                    [
                      if (task.dueDate != null) Dates.relative(task.dueDate!),
                      if (task.category != null) task.category!,
                      if (task.priority > 0) TaskCalc.priorities[task.priority],
                      if (task.reminderAt != null) 'напоминание ${Dates.time(task.reminderAt!)}',
                    ].join(' · '),
                    style: t.bodySmall?.copyWith(color: overdue ? p.error : null),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
