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

  /// Nomi dei pacchetti salvati (es. 'spells', 'privato.spells').
  Future<List<String>> names();

  /// Ultimo controllo degli aggiornamenti (null = mai). [scope]: 'public' o 'privato'.
  Future<DateTime?> lastCheck({String scope = 'public'});
  Future<void> setLastCheck(DateTime at, {String scope = 'public'});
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
  Future<List<String>> names() async => [
        for (final k in (await SharedPreferences.getInstance()).getKeys())
          if (k.startsWith(_prefix)) k.substring(_prefix.length),
      ];

  // 'public' usa la chiave storica senza suffisso.
  static String _checkKey(String scope) => scope == 'public' ? _lastCheck : '$_lastCheck.$scope';

  @override
  Future<DateTime?> lastCheck({String scope = 'public'}) async {
    final ms = (await SharedPreferences.getInstance()).getInt(_checkKey(scope));
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> setLastCheck(DateTime at, {String scope = 'public'}) async =>
      (await SharedPreferences.getInstance()).setInt(_checkKey(scope), at.millisecondsSinceEpoch);
}

/// Memoria finta per i test.
class MemoryPackStore implements PackStore {
  final Map<String, String> packs = {};
  final Map<String, DateTime> checks = {};

  @override
  Future<String?> read(String pack) async => packs[pack];
  @override
  Future<void> write(String pack, String json) async => packs[pack] = json;
  @override
  Future<void> remove(String pack) async => packs.remove(pack);
  @override
  Future<List<String>> names() async => packs.keys.toList();
  @override
  Future<DateTime?> lastCheck({String scope = 'public'}) async => checks[scope];
  @override
  Future<void> setLastCheck(DateTime at, {String scope = 'public'}) async => checks[scope] = at;
}
