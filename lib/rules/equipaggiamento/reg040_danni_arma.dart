// REG040 — Danni di un'arma (cartella: equipaggiamento).
// Regola: dado dell'arma + modificatore della caratteristica usata per colpire (REG039);
//   arma versatile impugnata a due mani in mischia → dado tra parentesi; attacco extra di
//   un'arma leggera (e attacco in più di Doppio fendente) → il modificatore non si somma, a
//   meno che sia negativo.
// Fonte: SRD 5.2.1 pp. 89-90 (inglese), "Light", "Versatile", "Cleave".
// Esempio: Spada lunga a due mani, FOR +3 → 1d10 + 3; Pugnale come attacco extra, DES +3 →
//   1d4 (+0); con FOR −1 → 1d4 − 1.
// Test: test/rules/equipaggiamento/reg040_danni_arma_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg040Info =
    RuleInfo(code: 'REG040', folder: 'equipaggiamento', file: 'reg040_danni_arma', srdPage: 89);

/// Danni: dado da tirare + parte fissa spiegata.
class WeaponDamage {
  const WeaponDamage(this.dice, this.modifier);

  /// Es. '1d10' (o '1' per la cerbottana).
  final String dice;
  final Explained<int> modifier;
}

WeaponDamage weaponDamage({
  required String dice,
  required int abilityMod,
  String? versatileDice,
  bool twoHandedMelee = false,
  bool extraAttack = false,
}) {
  final mod = extraAttack && abilityMod > 0 ? 0 : abilityMod;
  return WeaponDamage(
    twoHandedMelee && versatileDice != null ? versatileDice : dice,
    Explained.sum([ExplainStep('mod.ability', mod)]),
  );
}
