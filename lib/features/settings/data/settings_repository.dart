import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/db_provider.dart';
import '../../life_score/domain/life_score_calc.dart';

/// Типизированные настройки поверх таблицы app_settings (key/value).
class AppPrefs {
  const AppPrefs(this.raw);
  final Map<String, String> raw;

  String get userName => raw['user_name'] ?? '';
  bool get onboarded => raw['onboarded'] == '1';

  ThemeMode get themeMode => switch (raw['theme']) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };

  /// metric — кг/см (единственная поддерживаемая сейчас система).
  String get units => raw['units'] ?? 'metric';

  int get workoutTarget => int.tryParse(raw['workout_target'] ?? '') ?? 3;

  LifeScoreWeights get lifeScoreWeights {
    final s = raw['life_score_weights'];
    if (s == null) return LifeScoreWeights.defaults;
    try {
      return LifeScoreWeights.fromMap(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return LifeScoreWeights.defaults;
    }
  }

  bool notif(String key) => raw['notif_$key'] == '1';
  int notifMinutes(String key, int def) =>
      int.tryParse(raw['notif_${key}_time'] ?? '') ?? def;

  /// Битовая маска дней тренировок (Пн = 1 ... Вс = 64).
  int get workoutDays => int.tryParse(raw['notif_workout_days'] ?? '') ?? 21;
  int get measurementWeekday =>
      int.tryParse(raw['notif_measure_weekday'] ?? '') ?? 7;
}

class SettingsRepository {
  SettingsRepository(this.db);
  final AppDatabase db;

  Stream<AppPrefs> watch() => db.select(db.appSettings).watch().map(
      (rows) => AppPrefs({for (final r in rows) r.key: r.value}));

  Future<AppPrefs> load() async {
    final rows = await db.select(db.appSettings).get();
    return AppPrefs({for (final r in rows) r.key: r.value});
  }

  Future<void> set(String key, String? value) async {
    if (value == null) {
      await (db.delete(db.appSettings)..where((t) => t.key.equals(key))).go();
    } else {
      await db
          .into(db.appSettings)
          .insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));
    }
  }

  Future<void> setMany(Map<String, String?> values) async {
    await db.transaction(() async {
      for (final e in values.entries) {
        await set(e.key, e.value);
      }
    });
  }

  Future<void> setWeights(LifeScoreWeights w) =>
      set('life_score_weights', jsonEncode(w.toMap()));

  Future<void> setTheme(ThemeMode m) => set(
      'theme',
      switch (m) {
        ThemeMode.light => 'light',
        ThemeMode.system => 'system',
        ThemeMode.dark => 'dark',
      });
}

final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));

final prefsProvider = StreamProvider<AppPrefs>(
    (ref) => ref.watch(settingsRepositoryProvider).watch());

/// Синхронный доступ с безопасным значением по умолчанию.
final prefsValueProvider = Provider<AppPrefs>(
    (ref) => ref.watch(prefsProvider).value ?? const AppPrefs({}));
