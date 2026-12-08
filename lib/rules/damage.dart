// MOTORE DI BASE — danni (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, glossario "Critical Hit"):
// - espressione: dadi + modificatore + tipo (es. 2d6 + 3 fuoco);
// - critico: si tirano DUE VOLTE tutti i dadi dei danni, il modificatore una volta;
// - più tipi nello stesso attacco: parti separate (resistenze diverse);
// - il danno non scende mai sotto 0.
// Solo Dart puro.
import 'explain.dart';

/// Tipi di danno 2024 come codici stabili (nomi nelle traduzioni).
enum DamageType {
  acid, bludgeoning, cold, fire, force, lightning, necrotic,
  piercing, poison, psychic, radiant, slashing, thunder,
}

class DamageDice {
  const DamageDice({required this.count, required this.sides, this.modifier = 0, required this.type});

  final int count;
  final int sides;
  final int modifier;
  final DamageType type;

  /// Dadi da tirare (raddoppiati con il critico).
  int diceToRoll({bool critical = false}) => critical ? count * 2 : count;

  /// Totale spiegato dai dadi già tirati (mai sotto 0).
  Explained<int> total(List<int> rolled, {bool critical = false}) {
    if (rolled.length != diceToRoll(critical: critical)) {
      throw ArgumentError('servono ${diceToRoll(critical: critical)} dadi, arrivati ${rolled.length}');
    }
    for (final r in rolled) {
      if (r < 1 || r > sides) throw RangeError.range(r, 1, sides, 'd$sides');
    }
    final dice = rolled.fold<int>(0, (a, b) => a + b);
    final raw = dice + modifier;
    return Explained(raw < 0 ? 0 : raw, [
      ExplainStep(critical ? 'die.damage.critical' : 'die.damage', dice, detail: 'd$sides'),
      ExplainStep('mod.damage', modifier),
      if (raw < 0) ExplainStep('min.zero', -raw),
    ]);
  }

  /// Lettura di "2d6+3" (senza tipo); null se il testo non è valido.
  static DamageDice? parse(String text, DamageType type) {
    final m = RegExp(r'^\s*(\d+)\s*d\s*(\d+)\s*(?:([+\-−])\s*(\d+))?\s*$').firstMatch(text);
    if (m == null) return null;
    final count = int.parse(m.group(1)!);
    final sides = int.parse(m.group(2)!);
    if (count < 1 || sides < 2) return null;
    final mod = m.group(4) == null ? 0 : int.parse(m.group(4)!) * (m.group(3) == '+' ? 1 : -1);
    return DamageDice(count: count, sides: sides, modifier: mod, type: type);
  }
}
