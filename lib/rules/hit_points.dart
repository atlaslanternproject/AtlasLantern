// MOTORE DI BASE — punti ferita (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, "Playing the Game" → Damage and Healing,
// glossario "Concentration", "Temporary Hit Points"):
// - i danni tolgono prima i PF temporanei, poi i PF;
// - morte istantanea se, arrivati a 0, il danno rimasto è ≥ PF massimi;
// - le cure non superano il massimo; a 0 PF qualunque cura azzera i tiri contro la morte;
// - concentrazione: TS Costituzione, CD = 10 o metà del danno (per difetto) se più
//   alta, massimo 30.
// PF temporanei che NON si sommano (si sceglie se tenere i vecchi o i nuovi): DA
// VERIFICARE sul PDF SRD 5.2 (regola del PHB 2024; non leggibile nella fonte usata).
// Tiri contro la morte: death_saves.dart. Solo Dart puro.

class HitPoints {
  const HitPoints({required this.current, required this.max, this.temp = 0})
      : assert(max > 0),
        assert(current >= 0 && current <= max),
        assert(temp >= 0);

  final int current;
  final int max;
  final int temp;

  bool get isZero => current == 0;

  /// Applica un danno già ridotto da resistenze ecc.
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

/// CD del tiro salvezza per mantenere la concentrazione.
int concentrationDc(int damage) {
  final half = damage ~/ 2;
  final dc = half > 10 ? half : 10;
  return dc > 30 ? 30 : dc;
}
