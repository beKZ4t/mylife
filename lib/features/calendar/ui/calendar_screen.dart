import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page.dart';
import '../../finance/providers/finance_providers.dart';
import '../../fitness/providers/fitness_providers.dart';
import '../../habits/providers/habits_providers.dart';
import '../../tasks/providers/tasks_providers.dart';
import '../../tasks/ui/task_form.dart';
import '../domain/calendar_builder.dart';

Color eventColor(AppPalette p, CalendarEventType t) => switch (t) {
      CalendarEventType.workout => p.warning,
      CalendarEventType.measurement => p.info,
      CalendarEventType.loanPayment => p.error,
      CalendarEventType.installmentPayment => const Color(0xFFF08AB4),
      CalendarEventType.depositTopUp => p.secondary,
      CalendarEventType.task => const Color(0xFFB98AF0),
      CalendarEventType.habits => p.primary,
    };

IconData eventIcon(CalendarEventType t) => switch (t) {
      CalendarEventType.workout => Icons.fitness_center_rounded,
      CalendarEventType.measurement => Icons.straighten_rounded,
      CalendarEventType.loanPayment => CupertinoIcons.money_dollar_circle_fill,
      CalendarEventType.installmentPayment => CupertinoIcons.calendar_badge_plus,
      CalendarEventType.depositTopUp => CupertinoIcons.lock_shield_fill,
      CalendarEventType.task => CupertinoIcons.square_list_fill,
      CalendarEventType.habits => CupertinoIcons.checkmark_seal_fill,
    };

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _month = Dates.monthStart(DateTime.now());
  DateTime _day = Dates.today();
  final Set<CalendarEventType> _types = CalendarEventType.values.toSet();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final events = CalendarBuilder.build(
      from: _month,
      to: Dates.nextMonthStart(_month),
      finance: ref.watch(financeSnapshotProvider).value,
      fitness: ref.watch(fitnessSnapshotProvider).value,
      habits: ref.watch(habitsSnapshotProvider).value,
      tasks: ref.watch(tasksProvider).value ?? const [],
    ).where((e) => _types.contains(e.type)).toList();
    final byDay = <int, List<CalendarEvent>>{};
    for (final e in events) {
      byDay.putIfAbsent(Dates.key(e.date), () => []).add(e);
    }
    final dayEvents = byDay[Dates.key(_day)] ?? const [];

    return PageScaffold(
      title: 'Календарь',
      actions: [
        IconButton(icon: const Icon(CupertinoIcons.add), onPressed: () => showTaskForm(context, due: _day)),
      ],
      children: [
        AppCard(
          child: Column(children: [
            Row(children: [
              IconButton(
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                  icon: const Icon(CupertinoIcons.chevron_left, size: 16)),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _month = Dates.monthStart(DateTime.now());
                    _day = Dates.today();
                  }),
                  child: Text(Dates.month(_month), textAlign: TextAlign.center, style: t.titleSmall),
                ),
              ),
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
            _grid(byDay),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 36,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final type in CalendarEventType.values)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  showCheckmark: false,
                  avatar: Icon(eventIcon(type), size: 14, color: eventColor(p, type)),
                  label: Text(type.label),
                  selected: _types.contains(type),
                  onSelected: (v) => setState(() => v ? _types.add(type) : _types.remove(type)),
                ),
              ),
          ]),
        ),
        SectionHeader(Dates.weekdayLong(_day)),
        if (dayEvents.isEmpty)
          AppCard(child: Text('Событий нет', style: TextStyle(color: p.textSecondary)))
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final e in dayEvents)
                ListRow(
                  leading: IconBubble(eventIcon(e.type), color: eventColor(p, e.type), size: 36),
                  title: e.title,
                  subtitle: [
                    e.type.label,
                    if (e.subtitle != null) e.subtitle!,
                    if (e.planned) 'план',
                    if (e.done) 'выполнено',
                  ].join(' · '),
                  onTap: e.route == null ? null : () => context.go(e.route!),
                ),
            ]),
          ),
      ],
    );
  }

  Widget _grid(Map<int, List<CalendarEvent>> byDay) {
    final p = AppPalette.of(context);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = _month.weekday - 1;
    final rows = ((offset + days) / 7).ceil();
    final today = Dates.today();
    return Column(children: [
      for (var r = 0; r < rows; r++)
        Row(children: [
          for (var c = 0; c < 7; c++)
            Expanded(
              child: () {
                final i = r * 7 + c - offset;
                if (i < 0 || i >= days) return const SizedBox(height: 46);
                final d = DateTime(_month.year, _month.month, i + 1);
                final ev = byDay[Dates.key(d)] ?? const [];
                final sel = Dates.sameDay(d, _day);
                final types = ev.map((e) => e.type).toSet().take(4).toList();
                return GestureDetector(
                  onTap: () => setState(() => _day = d),
                  child: Container(
                    height: 46,
                    margin: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      color: sel ? p.primary.withValues(alpha: 0.16) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Dates.sameDay(d, today) ? Border.all(color: p.primary, width: 1.2) : null,
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('${i + 1}',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                              color: sel ? p.primary : p.text)),
                      const SizedBox(height: 3),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        for (final ty in types)
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(color: eventColor(p, ty), shape: BoxShape.circle),
                          ),
                      ]),
                    ]),
                  ),
                );
              }(),
            ),
        ]),
    ]);
  }
}
