// Fornitori (Riverpod) delle impostazioni di gioco salvate sul dispositivo.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_mode.dart';
import '../data/local_settings_storage.dart';
import '../data/user_settings_repository.dart';
import 'settings_controller.dart';
final localSettingsStorageProvider =
    Provider<LocalSettingsStorage>((ref) {
  return LocalSettingsStorage();
});
final userSettingsRepositoryProvider =
    Provider<UserSettingsRepository>((ref) {
  final storage = ref.watch(
    localSettingsStorageProvider,
  );
  return UserSettingsRepository(
    storage,
  );
});
final settingsControllerProvider =
    NotifierProvider<SettingsController, DiceMode>(
  SettingsController.new,
);
final settingsLoaderProvider =
    FutureProvider<void>((ref) async {
  final controller =
      ref.read(
        settingsControllerProvider.notifier,
      );
  await controller.loadSettings();
});