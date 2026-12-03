// Stato delle preferenze "Notifiche" (notification_settings.dart), salvate sul
// dispositivo (chiave notifications.v1) e lette in main.dart prima di aprire l'app.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_settings_storage.dart';
import '../domain/notification_settings.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero le scelte).
const String notificationStorageKey = 'notifications.v1';

Future<NotificationSettings> loadSavedNotifications(LocalSettingsStorage storage) async {
  final raw = await storage.readString(notificationStorageKey);
  if (raw == null) return const NotificationSettings();
  try {
    return NotificationSettings.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  } on FormatException {
    return const NotificationSettings();
  }
}

final initialNotificationProvider =
    Provider<NotificationSettings>((ref) => const NotificationSettings());

final notificationProvider =
    NotifierProvider<NotificationController, NotificationSettings>(NotificationController.new);

class NotificationController extends Notifier<NotificationSettings> {
  @override
  NotificationSettings build() => ref.read(initialNotificationProvider);

  Future<void> update(NotificationSettings value) async {
    state = value;
    await ref
        .read(localSettingsStorageProvider)
        .writeString(notificationStorageKey, jsonEncode(value.toMap()));
  }
}
