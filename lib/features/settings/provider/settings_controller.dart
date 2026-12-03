// Controllo del modo di tiro: lo carica e lo salva sul dispositivo.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_mode.dart';
import '../data/user_settings_repository.dart';
import 'settings_provider.dart';
class SettingsController
    extends Notifier<DiceMode> {
  UserSettingsRepository get repository =>
      ref.read(
        userSettingsRepositoryProvider,
      );
  @override
  DiceMode build() {
    return DiceMode.manual;
  }
  Future<void> loadSettings() async {
    state =
        await repository.getDiceMode();
  }
  Future<void> setDiceMode(
    DiceMode mode,
  ) async {
    state = mode;
    await repository.saveDiceMode(
      mode,
    );
  }
}