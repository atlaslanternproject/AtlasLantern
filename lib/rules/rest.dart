// MOTORE DI BASE — riposi (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, glossario "Short Rest", "Long Rest",
// "Hit Point Dice"):
// - riposo breve (1 ora, serve almeno 1 PF): si spendono Dadi Vita; ognuno cura
//   dado + mod. Costituzione, MINIMO 1; interrotto (iniziativa, incantesimo non
//   trucchetto, danni) = nessun beneficio;
// - riposo lungo (almeno 8 ore): tutti i PF, TUTTI i Dadi Vita spesi, Indebolimento
//   −1; poi almeno 16 ore prima del prossimo; interrotto dopo almeno 1 ora = benefici
//   di un riposo breve (o si riprende con 1 ora in più per interruzione);
// - le risorse con ricarica diversa (es. Magia del patto = riposo breve) dichiarano
//   da sole quando si ricaricano.
// Il DM decide se il riposo è possibile: il motore calcola soltanto. Solo Dart puro.
import 'hit_points.dart';

enum RestKind { short, long }

/// Ore minime di attesa tra un riposo lungo e il successivo.
const int hoursBetweenLongRests = 16;

/// Cura di un Dado Vita: dado + mod. Costituzione, minimo 1.
int hitDieHealing(int rolled, int conMod) {
  final v = rolled + conMod;
  return v < 1 ? 1 : v;
}

/// Stato da riposare (PF, Dadi Vita, Indebolimento).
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

  /// Riposo lungo completo. I PF temporanei finiscono con il riposo lungo (regola
  /// del PHB 2024 — DA VERIFICARE sul PDF SRD 5.2).
  RestState longRest() => RestState(
        hp: HitPoints(current: hp.max, max: hp.max),
        hitDiceLeft: hitDiceMax,
        hitDiceMax: hitDiceMax,
        exhaustion: exhaustion > 0 ? exhaustion - 1 : 0,
      );
}

/// Si può iniziare un riposo lungo? (almeno 16 ore dalla fine del precedente).
bool canStartLongRest(DateTime? lastLongRestEnd, DateTime now) =>
    lastLongRestEnd == null || now.difference(lastLongRestEnd).inHours >= hoursBetweenLongRests;
