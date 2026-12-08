import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show kIsWasm, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/db_provider.dart';
import '../../backup/ui/backup_screen.dart';
import '../../notifications/notification_providers.dart';
import '../../notifications/notification_service.dart';
import '../data/settings_repository.dart';

String _hm(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pal = AppPalette.of(context);
    final prefs = ref.watch(prefsValueProvider);
    final repo = ref.read(settingsRepositoryProvider);
    final rates = prefs.rates;

    Widget group(List<Widget> rows) => AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4), child: Column(children: rows));

    return PageScaffold(
      title: 'Настройки',
      children: [
        const SectionHeader('Профиль'),
        group([
          ListRow(
            title: 'Имя пользователя',
            subtitle: prefs.userName.isEmpty ? 'Не указано' : prefs.userName,
            onTap: () => _editName(context, ref, prefs.userName),
          ),
        ]),
        const SectionHeader('Внешний вид и единицы'),
        group([
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Segmented<ThemeMode>(
              value: prefs.themeMode,
              items: const {ThemeMode.dark: 'Тёмная', ThemeMode.light: 'Светлая', ThemeMode.system: 'Системная'},
              onChanged: repo.setTheme,
            ),
          ),
          ListRow(
            title: 'Валюта итогов',
            subtitle: 'Все сводные суммы приводятся к ${prefs.currency}',
            trailing: '${prefs.currency} ${Money.symbol(prefs.currency)}',
          ),
          const ListRow(
            title: 'Единицы измерения',
            subtitle: 'Вес — кг, объёмы — см',
            trailing: 'Метрические',
          ),
          ListRow(
            title: 'Курсы валют',
            subtitle: rates.isEmpty
                ? 'Не заданы — счета в USD/EUR/RUB не войдут в итоги'
                : rates.entries.map((e) => '1 ${e.key} = ${Money.format(e.value ~/ 100)}').join(' · '),
            onTap: () => _editRates(context, ref, rates),
          ),
        ]),
        const SectionHeader('Life Score'),
        group([
          ListRow(
            title: 'Веса направлений',
            subtitle: () {
              final w = prefs.lifeScoreWeights;
              return 'Финансы ${w.finance}% · Фитнес ${w.fitness}% · Привычки ${w.habits}% · Цели ${w.goalsTasks}%';
            }(),
            onTap: () => context.go('/life-score'),
          ),
          ListRow(
            title: 'Цель тренировок в неделю',
            trailing: '${prefs.workoutTarget}',
            onTap: () => _editWorkoutTarget(context, ref, prefs.workoutTarget),
          ),
        ]),
        const SectionHeader('Уведомления'),
        if (kIsWeb)
          AppCard(
            child: Text(
                'В веб-версии напоминаний нет: Safari не умеет показывать локальные уведомления по расписанию. '
                'Они работают только в iOS-приложении.',
                style: Theme.of(context).textTheme.bodySmall),
          )
        else ...[
          group([
            for (final key in NotifKeys.labels.keys) _NotifRow(notifKey: key),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
                'Разрешение iOS запрашивается только при включении. Напоминания привычек задаются в самой привычке.',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
        const SectionHeader('Данные'),
        group([
          ListRow(title: 'Экспорт и импорт', subtitle: 'JSON-копия всех данных', onTap: () => context.go('/more/backup')),
          ListRow(
            title: 'Проверить целостность базы',
            onTap: () async {
              final problems = await ref.read(databaseProvider).checkIntegrity();
              if (context.mounted) {
                showSnack(context, problems.isEmpty ? 'База данных в порядке' : problems.join('; '),
                    error: problems.isNotEmpty);
              }
            },
          ),
          InkWell(
            onTap: () => _wipe(context, ref),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(children: [
                Text('Удалить все данные', style: TextStyle(color: pal.error, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ]),
        const SectionHeader('О приложении'),
        group([
          const ListRow(title: 'MyLife', subtitle: 'Финансы, фитнес, привычки, цели и задачи', trailing: '1.0.0'),
          // Диагностика скорости в веб-версии: какая сборка реально загрузилась.
          if (kIsWeb)
            const ListRow(
                title: 'Движок отрисовки',
                subtitle: kIsWasm ? 'Быстрый (WebAssembly)' : 'Совместимый (JavaScript)',
                trailing: kIsWasm ? 'WASM' : 'JS'),
          const ListRow(
            title: 'Хранение данных',
            subtitle: 'Только на этом устройстве, одна база SQLite. Без регистрации и интернета. '
                'Схема базы v${AppDatabase.currentSchemaVersion}.',
          ),
        ]),
      ],
    );
  }

  Future<void> _editName(BuildContext context, WidgetRef ref, String current) async {
    final c = TextEditingController(text: current);
    await showFormSheet(context,
        title: 'Имя',
        builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(controller: c, autofocus: true, decoration: const InputDecoration(labelText: 'Как к вам обращаться')),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: () async {
                  await ref.read(settingsRepositoryProvider).set('user_name', c.text.trim().isEmpty ? null : c.text.trim());
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Сохранить'),
              ),
            ]));
  }

  Future<void> _editWorkoutTarget(BuildContext context, WidgetRef ref, int current) async {
    final c = TextEditingController(text: '$current');
    await showFormSheet(context,
        title: 'Тренировок в неделю',
        builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              NumberField(controller: c, label: 'Цель (1–14)', decimal: false),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: () async {
                  final n = int.tryParse(c.text);
                  if (n == null || n < 1 || n > 14) {
                    showSnack(ctx, 'От 1 до 14', error: true);
                    return;
                  }
                  await ref.read(settingsRepositoryProvider).set('workout_target', '$n');
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Сохранить'),
              ),
            ]));
  }

  Future<void> _editRates(BuildContext context, WidgetRef ref, Map<String, int> rates) async {
    // Курс хранится ×10 000 в тиынах: 1 USD = 520,35 ₸ -> 52035 тиын × 10 000 / 100.
    final cs = {
      for (final cur in Money.supportedCurrencies.where((c) => c != 'KZT'))
        cur: TextEditingController(text: rates[cur] == null ? '' : Money.toInput(rates[cur]! ~/ 100)),
    };
    final form = GlobalKey<FormState>();
    await showFormSheet(context,
        title: 'Курсы валют',
        builder: (ctx) => Form(
              key: form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Курсы вводятся вручную (без интернета) и используются только для сводных итогов.',
                    style: Theme.of(ctx).textTheme.bodySmall),
                formGap,
                for (final e in cs.entries) ...[
                  MoneyField(controller: e.value, label: '1 ${e.key} =', required: false),
                  formGap,
                ],
                FilledButton(
                  onPressed: () async {
                    if (!form.currentState!.validate()) return;
                    final out = <String, int>{};
                    for (final e in cs.entries) {
                      final v = Money.parse(e.value.text);
                      if (v != null && v > 0) out[e.key] = v * 100;
                    }
                    await ref.read(settingsRepositoryProvider).setRates(out);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
              ]),
            ));
  }

  Future<void> _wipe(BuildContext context, WidgetRef ref) async {
    final first = await confirmDelete(context,
        title: 'Удалить все данные?',
        message: 'Счета, операции, тренировки, привычки, цели, задачи и история будут удалены.');
    if (!first || !context.mounted) return;
    final second = await confirmDelete(context,
        title: 'Точно удалить?',
        message: 'Перед удалением будет сохранена резервная копия на устройстве. Остальное отменить нельзя.',
        action: 'Удалить всё');
    if (!second || !context.mounted) return;
    await runGuarded(context, () async {
      final backup = await ref.read(backupServiceProvider).exportLocal(prefix: 'pre_wipe');
      await ref.read(databaseProvider).wipeAllData();
      await ref.read(notificationServiceProvider).cancelAll();
      if (context.mounted) showSnack(context, 'Данные удалены. Копия: ${backup.name}');
    });
  }
}

/// Переключатель уведомления с настройкой времени/дней.
class _NotifRow extends ConsumerWidget {
  const _NotifRow({required this.notifKey});
  final String notifKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsValueProvider);
    final repo = ref.read(settingsRepositoryProvider);
    final on = prefs.notif(notifKey);
    String? sub;
    VoidCallback? configure;
    if (notifKey == NotifKeys.workouts) {
      final m = prefs.notifMinutes(notifKey, 18 * 60);
      sub = '${[
        for (var d = 1; d <= 7; d++)
          if ((prefs.workoutDays & (1 << (d - 1))) != 0) Dates.weekdaysShort[d - 1]
      ].join(', ')} в ${_hm(m)}';
      configure = () => _configureWorkouts(context, ref, prefs);
    } else if (notifKey == NotifKeys.measurements) {
      final m = prefs.notifMinutes(notifKey, 9 * 60);
      sub = '${Dates.weekdaysShort[prefs.measurementWeekday - 1]} в ${_hm(m)}';
      configure = () => _configureMeasure(context, ref, prefs);
    } else if (notifKey == NotifKeys.loans || notifKey == NotifKeys.installments) {
      sub = 'За день до платежа, 10:00';
    } else if (notifKey == NotifKeys.goals) {
      sub = 'За 3 дня до дедлайна';
    } else if (notifKey == NotifKeys.tasks) {
      sub = 'Во время, указанное в задаче';
    } else if (notifKey == NotifKeys.habits) {
      sub = 'Во время, указанное в привычке';
    }
    return Row(children: [
      Expanded(
        child: InkWell(
          onTap: on ? configure : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(NotifKeys.labels[notifKey]!, style: Theme.of(context).textTheme.titleSmall),
              if (sub != null) Text(sub, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
      ),
      CupertinoSwitch(
        value: on,
        activeTrackColor: AppPalette.of(context).primary,
        onChanged: (v) async {
          if (!v) {
            await repo.set('notif_$notifKey', null);
            return;
          }
          final ok = await enableNotifications(ref, notifKey);
          if (!ok && context.mounted) {
            showSnack(context, 'Уведомления запрещены. Разрешите их в Настройки iOS → MyLife.', error: true);
          }
        },
      ),
    ]);
  }

  Future<int?> _pickTime(BuildContext context, int minutes) async {
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _configureWorkouts(BuildContext context, WidgetRef ref, AppPrefs prefs) async {
    var days = prefs.workoutDays;
    var minutes = prefs.notifMinutes(NotifKeys.workouts, 18 * 60);
    await showFormSheet(context,
        title: 'Напоминания о тренировках',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Wrap(spacing: 6, children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      showCheckmark: false,
                      label: Text(Dates.weekdaysShort[d - 1]),
                      selected: (days & (1 << (d - 1))) != 0,
                      onSelected: (_) => set(() => days ^= 1 << (d - 1)),
                    ),
                ]),
                formGap,
                OutlinedButton(
                  onPressed: () async {
                    final m = await _pickTime(ctx, minutes);
                    if (m != null) set(() => minutes = m);
                  },
                  child: Text('Время: ${_hm(minutes)}'),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () async {
                    await ref.read(settingsRepositoryProvider).setMany({
                      'notif_workout_days': '$days',
                      'notif_${NotifKeys.workouts}_time': '$minutes',
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
              ]),
            ));
  }

  Future<void> _configureMeasure(BuildContext context, WidgetRef ref, AppPrefs prefs) async {
    var weekday = prefs.measurementWeekday;
    var minutes = prefs.notifMinutes(NotifKeys.measurements, 9 * 60);
    await showFormSheet(context,
        title: 'Еженедельные измерения',
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Wrap(spacing: 6, children: [
                  for (var d = 1; d <= 7; d++)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(Dates.weekdaysShort[d - 1]),
                      selected: weekday == d,
                      onSelected: (_) => set(() => weekday = d),
                    ),
                ]),
                formGap,
                OutlinedButton(
                  onPressed: () async {
                    final m = await _pickTime(ctx, minutes);
                    if (m != null) set(() => minutes = m);
                  },
                  child: Text('Время: ${_hm(minutes)}'),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () async {
                    await ref.read(settingsRepositoryProvider).setMany({
                      'notif_measure_weekday': '$weekday',
                      'notif_${NotifKeys.measurements}_time': '$minutes',
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Сохранить'),
                ),
              ]),
            ));
  }
}
