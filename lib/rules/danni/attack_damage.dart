// DANNI — i dadi di danno di un attacco (31/12/2026), uguali per i mostri e per la vista Battaglia
// della scheda: quanti dadi, quante facce, la parte fissa e il tipo. Con [count] 0 il danno è fisso
// (colpo senz'armi, cerbottana). Critico: REG017. Solo Dart puro.
import 'dmg.dart';

class AttackDamage {
  const AttackDamage({this.count = 0, this.sides = 0, this.modifier = 0, this.type, this.dieMinimum = 1});

  /// Da "2d6", da "2d4+2" (il +2 si somma a [modifier]) oppure da un numero fisso ("1").
  factory AttackDamage.of(String dice, int modifier, Dmg? type) {
    if (dice.split('+') case [final d, final plus]) return AttackDamage.of(d.trim(), modifier + int.parse(plus.trim()), type);
    final p = dice.split('d'), n = int.tryParse(p.first) ?? 0;
    return p.length == 2 ? AttackDamage(count: n, sides: int.parse(p.last), modifier: modifier, type: type) : AttackDamage(modifier: n + modifier, type: type);
  }

  final int count;
  final int sides;
  final int modifier;

  /// null = il tipo si sceglie quando si attacca.
  final Dmg? type;

  /// Il valore più basso che un dado può contare (Combattere con armi possenti: 1 e 2 valgono 3).
  final int dieMinimum;
  AttackDamage atLeast(int minimum) => AttackDamage(count: count, sides: sides, modifier: modifier, type: type, dieMinimum: minimum);
  int die(int roll) => roll < dieMinimum ? dieMinimum : roll;

  /// Dadi da tirare: il doppio con un colpo critico (REG017).
  int diceToRoll({bool critical = false}) => critical ? count * 2 : count;

  /// Totale con i dadi già sommati, mai sotto 0.
  int total(int rolled) => rolled + modifier < 0 ? 0 : rolled + modifier;

  /// "2d6 + 3", "1d4 − 1" oppure "4".
  @override
  String toString() {
    if (count == 0) return '$modifier';
    return '${count}d$sides${modifier == 0 ? '' : ' ${modifier > 0 ? '+' : '−'} ${modifier.abs()}'}';
  }
}
