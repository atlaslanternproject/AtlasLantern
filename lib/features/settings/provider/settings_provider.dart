import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    Provider<SettingsController>((ref) {
  final repository = ref.watch(
    userSettingsRepositoryProvider,
  );
  return SettingsController(
    repository,
  );
});
final settingsLoaderProvider =
    FutureProvider<void>((ref) async {
  final controller =
      ref.read(
        settingsControllerProvider,
      );

  await controller.loadSettings();
});