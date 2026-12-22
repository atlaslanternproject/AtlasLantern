// REG021 — Riposo breve (Dadi Vita) (cartella: riposo).
// Regola: 1 ora, serve almeno 1 PF; ogni Dado Vita speso cura dado + modificatore di Costituzione,
//   minimo 1. Il DM decide se il riposo è possibile.
// Fonte: SRD 5.2.1 p. 188 (inglese).
// Esempio: Dado Vita 1 con Costituzione −1 → cura 1 (minimo).
// Test: test/rules/riposo/reg021_riposo_breve_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../punti_ferita/reg019_punti_ferita.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg021Info = RuleInfo(code: 'REG021', folder: 'riposo', file: 'reg021_riposo_breve', srdPage: 188);

enum RestKind { short, long }

/// Cura di un Dado Vita: dado + mod. Costituzione, minimo 1.
int hitDieHealing(int rolled, int conMod) {
  final v = rolled + conMod;
  return v < 1 ? 1 : v;
}

/// Stato da riposare (PF, Dadi Vita, Indebolimento). Riposo lungo: REG022.
class RestState {
  const RestState({required this.hp, required this.hitDiceLeft, required this.hitDiceMax, this.exhaustion = 0});

  final HitPoints hp;
  final int hitDiceLeft;
  final int hitDiceMax;
  final int exhaustion;

  /// Riposo breve: spende i Dadi Vita tirati ([rolls]), uno per valore.
  RestState shortRest(List<int> rolls, int conMod) {
    if (hp.isZero) throw StateError('serve almeno 1 PF per un riposo breve');
    if (rolls.length > hitDiceLeft) throw ArgumentError('Dadi Vita insufficienti');
    final healed = rolls.fold<int>(0, (a, r) => a + hitDieHealing(r, conMod));
    return RestState(
      hp: hp.heal(healed),
      hitDiceLeft: hitDiceLeft - rolls.length,
      hitDiceMax: hitDiceMax,
      exhaustion: exhaustion,
    );
  }
}
