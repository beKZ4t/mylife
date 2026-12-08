import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/icons.dart';
import '../../../data/database/app_database.dart';
import '../../notifications/notification_providers.dart';
import '../../notifications/notification_service.dart';
import '../../settings/data/settings_repository.dart';
import '../data/habits_repository.dart';
import '../domain/habit_calc.dart';
import '../providers/habits_providers.dart';

/// Кнопка-отметка привычки на день.
class HabitCheck extends ConsumerWidget {
  const HabitCheck({super.key, required this.view, required this.day, this.size = 34});
  final HabitView view;
  final DateTime day;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.of(context);
    final done = view.doneOn(day);
    final future = Dates.day(day).isAfter(Dates.today());
    final hit = size < 44 ? 44.0 : size; // зона нажатия не меньше 44×44
    return Semantics(
      button: true,
      checked: done,
      label: view.habit.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: future
            ? null
            : () {
                HapticFeedback.selectionClick();
                runGuarded(context, () => ref.read(habitsRepositoryProvider).toggle(view.habit.id, day));
              },
        child: SizedBox(
          width: hit,
          height: hit,
          child: Center(
            child: AnimatedContainer(
              duration: AppDurations.fast,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: done ? p.primary : Colors.transparent,
                shape: BoxShape.circle,
                // Граница пустого кружка — 3:1 к фону, чтобы её было видно.
                border: Border.all(color: done ? p.primary : p.outline, width: 2),
              ),
              child: done ? Icon(Icons.check_rounded, size: size * 0.6, color: p.onPrimary) : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Нижняя панель «Отметить привычку» (быстрое действие с главной).
Future<void> showTodayHabitsSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _TodaySheet(),
    );

class _TodaySheet extends ConsumerWidget {
  const _TodaySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(habitsSnapshotProvider).value;
    final today = Dates.today();
    final list = snap?.scheduledOn(today) ?? const [];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Привычки на сегодня', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.md),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(snap?.active.isEmpty ?? true
                ? 'Привычек пока нет.'
                : 'На сегодня ничего не запланировано.'),
          ),
        for (final h in list)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Icon(AppIcons.of(h.habit.icon), color: AppPalette.of(context).primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(h.habit.name, style: Theme.of(context).textTheme.titleSmall)),
              Text('серия ${h.stats.currentStreak}', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(width: AppSpacing.md),
              HabitCheck(view: h, day: today),
            ]),
          ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: () {
            Navigator.pop(context);
            showHabitForm(context);
          },
          child: const Text('Новая привычка'),
        ),
      ]),
    );
  }
}

Future<void> showHabitForm(BuildContext context, {Habit? habit}) => showFormSheet(context,
    title: habit == null ? 'Новая привычка' : 'Редактировать привычку', builder: (_) => _HabitForm(habit: habit));

class _HabitForm extends ConsumerStatefulWidget {
  const _HabitForm({this.habit});
  final Habit? habit;
  @override
  ConsumerState<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<_HabitForm> {
  final _form = GlobalKey<FormState>();
  late final h = widget.habit;
  late final _name = TextEditingController(text: h?.name);
  late String _icon = h?.icon ?? 'check';
  late String _schedule = h?.scheduleType ?? 'daily';
  late int _days = h?.weekdays ?? HabitCalc.allDays;
  late int? _reminder = h?.reminderMinutes;

  static const _examples = [
    ('Выпить воду', 'water'),
    ('Тренировка', 'gym'),
    ('Прогулка', 'walk'),
    ('Чтение', 'book'),
    ('Изучение английского', 'lang'),
    ('Ранний сон', 'sleep'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (h == null) ...[
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final e in _examples)
              ActionChip(
                avatar: Icon(AppIcons.of(e.$2), size: 16),
                label: Text(e.$1),
                onPressed: () => setState(() {
                  _name.text = e.$1;
                  _icon = e.$2;
                }),
              ),
          ]),
          formGap,
        ],
        TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Введите название' : null),
        formGap,
        Text('Иконка', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final k in AppIcons.habitKeys)
            GestureDetector(
              onTap: () => setState(() => _icon = k),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _icon == k ? p.primary.withValues(alpha: 0.2) : p.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: _icon == k ? p.primary : p.divider),
                ),
                child: Icon(AppIcons.of(k), color: _icon == k ? p.primary : p.textSecondary, size: 20),
              ),
            ),
        ]),
        formGap,
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'daily', label: Text('Каждый день')),
            ButtonSegment(value: 'weekly', label: Text('По дням недели')),
          ],
          selected: {_schedule},
          onSelectionChanged: (s) => setState(() => _schedule = s.first),
        ),
        if (_schedule == 'weekly') ...[
          formGap,
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var d = 1; d <= 7; d++)
              GestureDetector(
                onTap: () => setState(() => _days ^= HabitCalc.bit(d)),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (_days & HabitCalc.bit(d)) != 0 ? p.primary : p.surface,
                  ),
                  child: Text(Dates.weekdaysShort[d - 1],
                      style: TextStyle(
                          color: (_days & HabitCalc.bit(d)) != 0 ? p.onPrimary : p.text,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              ),
          ]),
        ],
        if (!kIsWeb) ...[
        formGap,
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Напоминание'),
          subtitle: _reminder == null
              ? null
              : Text('${(_reminder! ~/ 60).toString().padLeft(2, '0')}:${(_reminder! % 60).toString().padLeft(2, '0')}'),
          value: _reminder != null,
          onChanged: (v) async {
            if (!v) {
              setState(() => _reminder = null);
              return;
            }
            final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
            if (t != null) setState(() => _reminder = t.hour * 60 + t.minute);
          },
        ),
        ],
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ]),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(habitsRepositoryProvider);
    final ok = await runGuarded(context, () async {
      if (h == null) {
        await repo.addHabit(
            name: _name.text,
            icon: _icon,
            scheduleType: _schedule,
            weekdays: _days,
            reminderMinutes: _reminder);
      } else {
        await repo.updateHabit(h!.copyWith(
          name: _name.text.trim(),
          icon: _icon,
          scheduleType: _schedule,
          weekdays: _schedule == 'daily' ? HabitCalc.allDays : _days,
          reminderMinutes: Value(_reminder),
        ));
      }
      // Разрешение спрашиваем только когда пользователь включил напоминание.
      if (_reminder != null && !kIsWeb) {
        final prefs = ref.read(prefsValueProvider);
        if (!prefs.notif(NotifKeys.habits)) {
          final granted = await ref.read(notificationServiceProvider).requestPermission();
          if (granted) {
            await ref.read(settingsRepositoryProvider).set('notif_${NotifKeys.habits}', '1');
          }
        }
      }
    });
    if (ok && mounted) Navigator.pop(context);
  }
}
