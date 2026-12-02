// "Rimani connesso": salva, legge e cancella la scelta sul dispositivo.
// La applica main.dart all'avvio.
import 'package:shared_preferences/shared_preferences.dart';
class RememberMeStorage {
  static const _key = 'remember_me';
  static Future<void> save(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
  static Future<bool> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}