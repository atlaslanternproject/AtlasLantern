// COMPENDIO — pacchetti salvati sul dispositivo (08/12/2026): gli aggiornamenti
// scaricati da Hosting e il pacchetto privato. Così tutto funziona offline.
// Oggi in SharedPreferences (unica memoria già presente nell'app). Se i pacchetti
// diventano grandi (più di qualche MB) passare a file veri: basta un'altra classe
// che rispetta [PackStore] (scelta annotata in DA-CONFERMARE.md).
import 'package:shared_preferences/shared_preferences.dart';

abstract class PackStore {
  /// JSON del pacchetto salvato, o null.
  Future<String?> read(String pack);
  Future<void> write(String pack, String json);
  Future<void> remove(String pack);

  /// Ultimo controllo degli aggiornamenti (null = mai).
  Future<DateTime?> lastCheck();
  Future<void> setLastCheck(DateTime at);
}

class PrefsPackStore implements PackStore {
  // Chiavi stabili (non cambiarle: si perderebbero i pacchetti salvati).
  static const _prefix = 'compendium.pack.';
  static const _lastCheck = 'compendium.lastCheck';

  @override
  Future<String?> read(String pack) async =>
      (await SharedPreferences.getInstance()).getString('$_prefix$pack');

  @override
  Future<void> write(String pack, String json) async =>
      (await SharedPreferences.getInstance()).setString('$_prefix$pack', json);

  @override
  Future<void> remove(String pack) async =>
      (await SharedPreferences.getInstance()).remove('$_prefix$pack');

  @override
  Future<DateTime?> lastCheck() async {
    final ms = (await SharedPreferences.getInstance()).getInt(_lastCheck);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> setLastCheck(DateTime at) async =>
      (await SharedPreferences.getInstance()).setInt(_lastCheck, at.millisecondsSinceEpoch);
}

/// Memoria finta per i test.
class MemoryPackStore implements PackStore {
  final Map<String, String> packs = {};
  DateTime? last;

  @override
  Future<String?> read(String pack) async => packs[pack];
  @override
  Future<void> write(String pack, String json) async => packs[pack] = json;
  @override
  Future<void> remove(String pack) async => packs.remove(pack);
  @override
  Future<DateTime?> lastCheck() async => last;
  @override
  Future<void> setLastCheck(DateTime at) async => last = at;
}
