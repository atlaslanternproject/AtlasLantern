// Impostazioni di gioco salvate sul dispositivo: per ora il modo di tiro dei dadi.
import '../../../core/dice/dice_mode.dart';
import 'local_settings_storage.dart';
class UserSettingsRepository {
  final LocalSettingsStorage storage;
  UserSettingsRepository(
    this.storage,
  );
  static const String _diceModeKey = 'dice_mode';
  Future<void> saveDiceMode(
    DiceMode mode,
  ) async {
    await storage.writeString(
      _diceModeKey,
      mode.name,
    );
  }
  Future<DiceMode> getDiceMode() async {
    final value = await storage.readString(
      _diceModeKey,
    );
    if(value == DiceMode.automatic.name) {
      return DiceMode.automatic;
    }
    return DiceMode.manual;
  }
}