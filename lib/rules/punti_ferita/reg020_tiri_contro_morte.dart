// REG020 — Tiri salvezza contro la morte (cartella: punti_ferita).
// Regola: a 0 PF: d20 senza modificatori, 10 o più = successo; 3 successi = stabile, 3 fallimenti =
//   morte; 20 naturale = 1 PF; 1 naturale = due fallimenti; danno a 0 PF = un fallimento (due con
//   il critico).
// Fonte: SRD 5.2.1 p. 182 (inglese).
// Esempio: 1 successo e 1 fallimento, poi 1 naturale → 3 fallimenti: morte.
// Test: test/rules/punti_ferita/reg020_tiri_contro_morte_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg020Info = RuleInfo(code: 'REG020', folder: 'punti_ferita', file: 'reg020_tiri_contro_morte', srdPage: 182);

enum DeathState { dying, stable, dead, revived }

class DeathSaves {
  const DeathSaves({this.successes = 0, this.failures = 0});

  final int successes;
  final int failures;

  DeathState get state => failures >= 3
      ? DeathState.dead
      : successes >= 3
          ? DeathState.stable
          : DeathState.dying;

  /// Un tiro contro la morte. Con 20 naturale: [DeathState.revived] (1 PF) e conteggi azzerati.
  ({DeathSaves saves, DeathState state}) roll(int natural) {
    if (natural < 1 || natural > 20) throw RangeError.range(natural, 1, 20, 'd20');
    if (natural == 20) return (saves: const DeathSaves(), state: DeathState.revived);
    final next = natural == 1
        ? DeathSaves(successes: successes, failures: _cap(failures + 2))
        : natural >= 10
            ? DeathSaves(successes: _cap(successes + 1), failures: failures)
            : DeathSaves(successes: successes, failures: _cap(failures + 1));
    return (saves: next, state: next.state);
  }

  /// Danno subito a 0 PF: uno (o due con il critico) fallimenti.
  DeathSaves damaged({bool critical = false}) =>
      DeathSaves(successes: successes, failures: _cap(failures + (critical ? 2 : 1)));

  static int _cap(int v) => v > 3 ? 3 : v;
}
