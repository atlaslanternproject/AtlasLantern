// MOTORE DI BASE — tiri salvezza contro la morte (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, "Playing the Game" → Damage and Healing,
// glossario "Death Saving Throw"):
// - a inizio turno con 0 PF: d20 senza modificatori; 10 o più = successo;
// - 3 successi = stabile; 3 fallimenti = morte (non serve che siano di fila);
// - 20 naturale = torni a 1 PF; 1 naturale = due fallimenti;
// - danno mentre sei a 0 PF = un fallimento; colpo critico = due; se il danno è ≥
//   PF massimi = morte (hit_points.dart);
// - successi e fallimenti si azzerano quando recuperi PF o diventi stabile.
// Solo Dart puro.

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
