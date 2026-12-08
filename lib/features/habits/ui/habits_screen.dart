import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/icons.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/progress_ring.dart';
import '../data/habits_repository.dart';
import '../domain/habit_calc.dart';
import '../providers/habits_providers.dart';
import 'habit_widgets.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});
  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  DateTime _day = Dates.today();

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(habitsSnapshotProvider);
    return PageScaffold(
      title: 'Привычки',
      largeTitle: true,
      actions: [IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showHabitForm(context))],
      children: [AsyncView<HabitsSnapshot>(value: snap, builder: _body)],
    );
  }

  Widget _body(HabitsSnapshot s) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    if (s.habits.isEmpty) {
      return EmptyState(
        icon: CupertinoIcons.checkmark_seal,
        title: 'Привычек пока нет',
        message: 'Например: выпить воду, прогулка, чтение, английский, ранний сон',
        actionLabel: 'Создать привычку',
        onAction: () => showHabitForm(context),
      );
    }
    final today = Dates.today();
    final ws = Dates.weekStart(_day);
    final list = s.scheduledOn(_day);
    final done = list.where((h) => h.doneOn(_day)).length;
    final (d7, s7) = s.last7(today);
    final others = s.active.where((h) => !h.scheduledOn(_day)).toList();
    final archived = s.habits.where((h) => h.habit.archived).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // Неделя
      Row(children: [
        IconButton(
            onPressed: () => setState(() => _day = _day.subtract(const Duration(days: 7))),
            icon: const Icon(CupertinoIcons.chevron_left, size: 16)),
        for (var i = 0; i < 7; i++)
          Expanded(
            child: () {
              final d = ws.add(Duration(days: i));
              final sel = Dates.sameDay(d, _day);
              final sched = s.scheduledOn(d);
              final ratio = sched.isEmpty ? 0.0 : sched.where((h) => h.doneOn(d)).length / sched.length;
              return GestureDetector(
                onTap: d.isAfter(today) ? null : () => setState(() => _day = d),
                child: Column(children: [
                  Text(Dates.weekdaysShort[i],
                      style: TextStyle(fontSize: 11, color: sel ? p.primary : p.textSecondary)),
                  const SizedBox(height: 4),
                  ProgressRing(
                    value: d.isAfter(today) ? 0 : ratio,
                    size: 34,
                    stroke: 3.5,
                    center: Text('${d.day}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
                            color: d.isAfter(today) ? p.textSecondary : p.text)),
                  ),
                ]),
              );
            }(),
          ),
        IconButton(
            onPressed: ws.add(const Duration(days: 7)).isAfter(today)
                ? null
                : () => setState(() => _day = _day.add(const Duration(days: 7))),
            icon: const Icon(CupertinoIcons.chevron_right, size: 16)),
      ]),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        child: Row(children: [
          Expanded(
              child: MetricTile(
                  label: Dates.sameDay(_day, today) ? 'Сегодня' : Dates.long(_day),
                  value: '$done из ${list.length}')),
          Expanded(
              child: MetricTile(
                  label: 'За 7 дней', value: s7 == 0 ? '—' : '${(d7 * 100 / s7).round()}%')),
          Expanded(child: MetricTile(label: 'Лучшая серия', value: '${s.bestCurrentStreak} дн.')),
        ]),
      ),
      const SectionHeader('По расписанию'),
      if (list.isEmpty)
        AppCard(child: Text('На этот день ничего не запланировано', style: TextStyle(color: p.textSecondary)))
      else
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
          child: Column(children: [for (final h in list) _row(h, t)]),
        ),
      if (others.isNotEmpty) ...[
        const SectionHeader('Не по расписанию в этот день'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
          child: Column(children: [for (final h in others) _row(h, t)]),
        ),
      ],
      if (archived.isNotEmpty) ...[
        const SectionHeader('Архив'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
          child: Column(children: [
            for (final h in archived)
              ListRow(title: h.habit.name, onTap: () => context.go('/habits/${h.habit.id}')),
          ]),
        ),
      ],
    ]);
  }

  Widget _row(HabitView h, TextTheme t) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        IconBubble(AppIcons.of(h.habit.icon), size: 38),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: GestureDetector(
            onTap: () => context.go('/habits/${h.habit.id}'),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(h.habit.name, style: t.titleSmall),
              Text('${HabitCalc.scheduleLabel(h.habit)} · серия ${h.stats.currentStreak} дн.', style: t.bodySmall),
            ]),
          ),
        ),
        if (h.scheduledOn(_day))
          HabitCheck(view: h, day: _day)
        else
          Text('—', style: TextStyle(color: p.textSecondary)),
      ]),
    );
  }
}

class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});
  final int habitId;
  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  DateTime _month = Dates.monthStart(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final s = ref.watch(habitsSnapshotProvider).value;
    final v = s?.habits.where((h) => h.habit.id == widget.habitId).firstOrNull;
    if (s == null || v == null) return const PageScaffold(title: 'Привычка', children: []);
    final h = v.habit;
    final repo = ref.read(habitsRepositoryProvider);
    final today = Dates.today();

    // Выполнение по неделям (последние 8 недель).
    final weeks = <BarItem>[];
    for (var i = 7; i >= 0; i--) {
      final from = Dates.weekStart(today).subtract(Duration(days: 7 * i));
      final to = from.add(const Duration(days: 6));
      final (d, sch) = HabitCalc.completion(h, v.doneKeys, from, to.isAfter(today) ? today : to);
      weeks.add(BarItem('${from.day}.${from.month}', [sch == 0 ? 0 : d * 100 / sch]));
    }

    return PageScaffold(
      title: h.name,
      actions: [
        PopupMenuButton<String>(
          onSelected: (x) async {
            if (x == 'edit') showHabitForm(context, habit: h);
            if (x == 'archive') await repo.setArchived(h.id, !h.archived);
            if (!context.mounted) return;
            if (x == 'delete') {
              final ok = await confirmDelete(context,
                  title: 'Удалить привычку?', message: 'Вся история отметок будет удалена. Можно отправить в архив.');
              if (ok && context.mounted) {
                await repo.deleteHabit(h.id);
                if (context.mounted) context.pop();
              }
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
            PopupMenuItem(value: 'archive', child: Text(h.archived ? 'Вернуть из архива' : 'В архив')),
            const PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
      ],
      children: [
        AppCard(
          gradient: true,
          child: Column(children: [
            Row(children: [
              Expanded(child: MetricTile(label: 'Текущая серия', value: '${v.stats.currentStreak} дн.', large: true)),
              Expanded(child: MetricTile(label: 'Лучшая серия', value: '${v.stats.bestStreak} дн.', large: true)),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(
                  child: MetricTile(
                      label: 'Выполнение за 30 дней',
                      value: v.stats.rate30 == null ? '—' : '${(v.stats.rate30! * 100).round()}%')),
              Expanded(child: MetricTile(label: 'Всего отметок', value: '${v.stats.totalCompletions}')),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text(HabitCalc.scheduleLabel(h), style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        const SectionHeader('Календарь'),
        AppCard(
          child: Column(children: [
            Row(children: [
              IconButton(
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                  icon: const Icon(CupertinoIcons.chevron_left, size: 16)),
              Expanded(child: Text(Dates.month(_month), textAlign: TextAlign.center)),
              IconButton(
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                  icon: const Icon(CupertinoIcons.chevron_right, size: 16)),
            ]),
            Row(children: [
              for (final w in Dates.weekdaysShort)
                Expanded(
                    child: Text(w,
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: p.textSecondary))),
            ]),
            const SizedBox(height: 6),
            _MonthGrid(month: _month, view: v),
            const SizedBox(height: 6),
            Text('Нажмите на день, чтобы отметить или снять отметку.',
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        const SectionHeader('Выполнение по неделям, %'),
        AppCard(child: GroupedBarChart(items: weeks, colors: [p.primary], format: (x) => x.round().toString())),
      ],
    );
  }
}

class _MonthGrid extends ConsumerWidget {
  const _MonthGrid({required this.month, required this.view});
  final DateTime month;
  final HabitView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final first = DateTime(month.year, month.month, 1);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;
    final today = Dates.today();
    final cells = offset + days;
    final rows = (cells / 7).ceil();
    return Column(children: [
      for (var r = 0; r < rows; r++)
        Row(children: [
          for (var c = 0; c < 7; c++)
            Expanded(
              child: () {
                final i = r * 7 + c - offset;
                if (i < 0 || i >= days) return const SizedBox(height: 38);
                final d = DateTime(month.year, month.month, i + 1);
                final done = view.doneOn(d);
                final sched = view.scheduledOn(d);
                final future = d.isAfter(today);
                return GestureDetector(
                  onTap: future
                      ? null
                      : () => runGuarded(context, () => ref.read(habitsRepositoryProvider).toggle(view.habit.id, d)),
                  child: Container(
                    height: 34,
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done ? p.primary : (sched && !future ? p.surface : Colors.transparent),
                      borderRadius: BorderRadius.circular(8),
                      border: Dates.sameDay(d, today) ? Border.all(color: p.primary) : null,
                    ),
                    child: Text('${i + 1}',
                        style: TextStyle(
                            fontSize: 12,
                            color: done
                                ? const Color(0xFF06140A)
                                : (future || !sched ? p.textSecondary.withValues(alpha: 0.5) : p.text))),
                  ),
                );
              }(),
            ),
        ]),
    ]);
  }
}
