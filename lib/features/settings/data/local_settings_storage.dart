// Lettura e scrittura di impostazioni semplici sul dispositivo (shared_preferences).
import 'package:shared_preferences/shared_preferences.dart';
class LocalSettingsStorage {
  Future<void> writeString(
    String key,
    String value,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      value,
    );
  }
  Future<String?> readString(
    String key,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(
      key,
    );
  }
}