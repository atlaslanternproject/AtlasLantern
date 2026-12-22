// REG022 — Riposo lungo (cartella: riposo).
// Regola: almeno 8 ore: tutti i PF e tutti i Dadi Vita, Indebolimento −1, i PF temporanei
//   finiscono; poi almeno 16 ore prima del prossimo.
// Fonte: SRD 5.2.1 p. 186 (inglese).
// Esempio: finito alle 8:00 → il prossimo si può iniziare dalle 24:00.
// Test: test/rules/riposo/reg022_riposo_lungo_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../punti_ferita/reg019_punti_ferita.dart';
import 'reg021_riposo_breve.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg022Info = RuleInfo(code: 'REG022', folder: 'riposo', file: 'reg022_riposo_lungo', srdPage: 186);

/// Ore minime di attesa tra un riposo lungo e il successivo.
const int hoursBetweenLongRests = 16;

/// Si può iniziare un riposo lungo? (almeno 16 ore dalla fine del precedente).
bool canStartLongRest(DateTime? lastLongRestEnd, DateTime now) =>
    lastLongRestEnd == null || now.difference(lastLongRestEnd).inHours >= hoursBetweenLongRests;

extension LongRest on RestState {
  /// Riposo lungo completo (i PF temporanei finiscono).
  RestState longRest() => RestState(
        hp: HitPoints(current: hp.max, max: hp.max),
        hitDiceLeft: hitDiceMax,
        hitDiceMax: hitDiceMax,
        exhaustion: exhaustion > 0 ? exhaustion - 1 : 0,
      );
}
