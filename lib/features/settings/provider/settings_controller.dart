import '../../../../core/dice/dice_mode.dart';
import '../data/user_settings_repository.dart';
class SettingsController {
  final UserSettingsRepository repository;
  SettingsController(
    this.repository,
  );
  DiceMode diceMode = DiceMode.manual;
  Future<void> loadSettings() async {
    diceMode = await repository.getDiceMode();
  }
  Future<void> setDiceMode(
    DiceMode mode,
  ) async {
    diceMode = mode;

    await repository.saveDiceMode(
      mode,
    );
  }
  Future<void> saveSettings() async {
    await repository.saveDiceMode(
      diceMode,
    );
  }
}