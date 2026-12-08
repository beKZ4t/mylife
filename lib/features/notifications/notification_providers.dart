import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/data/settings_repository.dart';
import 'notification_service.dart';

final notificationServiceProvider = Provider((ref) => NotificationService());

/// Включает уведомления вида [key]. Разрешение системы запрашивается
/// только здесь — в момент, когда пользователь включает функцию.
/// Возвращает true, если уведомления включены.
Future<bool> enableNotifications(WidgetRef ref, String key) async {
  final prefs = ref.read(prefsValueProvider);
  if (prefs.notif(key)) return true;
  final granted = await ref.read(notificationServiceProvider).requestPermission();
  if (!granted) return false;
  await ref.read(settingsRepositoryProvider).set('notif_$key', '1');
  return true;
}
