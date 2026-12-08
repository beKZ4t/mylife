import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/finance/providers/finance_providers.dart';
import '../features/goals/providers/goals_providers.dart';
import '../features/habits/providers/habits_providers.dart';
import '../features/notifications/notification_providers.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/tasks/providers/tasks_providers.dart';
import 'router.dart';

class MyLifeApp extends ConsumerWidget {
  const MyLifeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsValueProvider);
    ref.watch(notificationSyncProvider);
    return MaterialApp.router(
      title: 'MyLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: prefs.themeMode,
      routerConfig: appRouter,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}

/// Перепланирует уведомления при изменении данных (с задержкой, чтобы не
/// дёргать систему на каждое нажатие).
final notificationSyncProvider = Provider<void>((ref) {
  final prefs = ref.watch(prefsValueProvider);
  final finance = ref.watch(financeSnapshotProvider).value;
  final habits = ref.watch(habitsSnapshotProvider).value;
  final tasks = ref.watch(tasksProvider).value ?? const [];
  final goals = ref.watch(goalsProvider).value ?? const [];
  final service = ref.watch(notificationServiceProvider);
  final timer = Timer(const Duration(seconds: 2), () {
    service.rescheduleAll(
      prefs: prefs,
      finance: finance,
      habits: habits,
      tasks: tasks,
      goals: [for (final g in goals) g.goal],
    );
  });
  ref.onDispose(timer.cancel);
});
