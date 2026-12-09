// REG019 — Punti ferita: danni, cure, PF temporanei (cartella: punti_ferita).
// Regola: i danni tolgono prima i PF temporanei, poi i PF; morte istantanea se il danno rimasto
//   dopo lo 0 è ≥ PF massimi; le cure non superano il massimo; i PF temporanei non si sommano (si
//   tiene il valore più alto, o sceglie il giocatore).
// Fonte: SRD 5.2.1 p. 184 (inglese).
// Esempio: PF 10/20 con 5 temporanei, 8 danni → 7/20, temporanei 0.
// Test: test/rules/punti_ferita/reg019_punti_ferita_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg019Info = RuleInfo(code: 'REG019', folder: 'punti_ferita', file: 'reg019_punti_ferita', srdPage: 184);

class HitPoints {
  const HitPoints({required this.current, required this.max, this.temp = 0})
      : assert(max > 0),
        assert(current >= 0 && current <= max),
        assert(temp >= 0);

  final int current;
  final int max;
  final int temp;

  bool get isZero => current == 0;

  /// Applica un danno già ridotto da resistenze ecc. (REG018).
  ({HitPoints hp, bool instantDeath, int absorbedByTemp}) takeDamage(int damage) {
    if (damage < 0) throw ArgumentError.value(damage, 'damage');
    final absorbed = damage < temp ? damage : temp;
    final remaining = damage - absorbed;
    final after = current - remaining;
    final overflow = after < 0 ? -after : 0;
    return (
      hp: HitPoints(current: after < 0 ? 0 : after, max: max, temp: temp - absorbed),
      instantDeath: after <= 0 && overflow >= max,
      absorbedByTemp: absorbed,
    );
  }

  HitPoints heal(int amount) {
    if (amount < 0) throw ArgumentError.value(amount, 'amount');
    final v = current + amount;
    return HitPoints(current: v > max ? max : v, max: max, temp: temp);
  }

  /// Nuovi PF temporanei: non si sommano; di base si tiene il valore più alto
  /// ([keepNew] = scelta del giocatore).
  HitPoints gainTemp(int amount, {bool? keepNew}) {
    final useNew = keepNew ?? amount > temp;
    return HitPoints(current: current, max: max, temp: useNew ? amount : temp);
  }
}
