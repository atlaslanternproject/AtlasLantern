// REG017 — Dadi di danno e colpo critico (cartella: danni).
// Regola: danno = dadi + modificatore, del suo tipo; con il critico si tirano due volte tutti i
//   dadi, il modificatore una volta; mai sotto 0.
// Fonte: SRD 5.2.1 p. 180 (inglese).
// Esempio: 2d6 + 3 con dadi 4 e 5 → 12; critico: 4 dadi + 3.
// Test: test/rules/danni/reg017_dadi_danno_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import 'dmg.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg017Info = RuleInfo(code: 'REG017', folder: 'danni', file: 'reg017_dadi_danno', srdPage: 180);

class DamageDice {
  const DamageDice({required this.count, required this.sides, this.modifier = 0, required this.type});

  final int count;
  final int sides;
  final int modifier;
  final Dmg type;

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
  static DamageDice? parse(String text, Dmg type) {
    final m = RegExp(r'^\s*(\d+)\s*d\s*(\d+)\s*(?:([+\-−])\s*(\d+))?\s*$').firstMatch(text);
    if (m == null) return null;
    final count = int.parse(m.group(1)!);
    final sides = int.parse(m.group(2)!);
    if (count < 1 || sides < 2) return null;
    final mod = m.group(4) == null ? 0 : int.parse(m.group(4)!) * (m.group(3) == '+' ? 1 : -1);
    return DamageDice(count: count, sides: sides, modifier: mod, type: type);
  }
}
