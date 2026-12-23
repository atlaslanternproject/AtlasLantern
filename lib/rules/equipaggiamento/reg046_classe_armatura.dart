// REG046 — Classe Armatura con armatura e scudo (cartella: equipaggiamento).
// Regola: senza armatura CA 10 + modificatore di Destrezza; con un'armatura la CA di base
//   della tabella (+ Destrezza se prevista, al massimo +2 per le armature medie); lo scudo
//   aggiunge +2 solo con l'addestramento negli scudi. Una sola armatura e un solo scudo per volta.
// Fonte: SRD 5.2.1 p. 92 (inglese), "Armor", "Armor Training", "One at a Time"; senza
//   armatura: p. 22 ("Armor Class") e p. 177 (glossario, "Armor Class").
// Esempio: Giaco di maglia (13 + Des max 2) con DES +3 e scudo addestrato → 13 + 2 + 2 = 17.
// Test: test/rules/equipaggiamento/reg046_classe_armatura_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg046Info =
    RuleInfo(code: 'REG046', folder: 'equipaggiamento', file: 'reg046_classe_armatura', srdPage: 92);

/// CA senza armatura (base), prima della Destrezza.
const int unarmoredBaseAc = 10;

/// Dati di un'armatura che servono al calcolo (dal compendio: acBase, addDex, dexMax).
class ArmorAc {
  const ArmorAc({required this.base, required this.addDex, this.dexMax});

  final int base;
  final bool addDex;
  final int? dexMax;
}

/// CA spiegata. [armor] null = senza armatura; [shieldBonus] null = senza scudo.
Explained<int> armorClass({
  required int dexMod,
  ArmorAc? armor,
  int? shieldBonus,
  bool shieldTrained = true,
}) {
  final a = armor ?? const ArmorAc(base: unarmoredBaseAc, addDex: true);
  final dex = !a.addDex ? 0 : (a.dexMax != null && dexMod > a.dexMax! ? a.dexMax! : dexMod);
  return Explained.sum([
    ExplainStep('base', a.base),
    ExplainStep('mod.ability', dex, detail: 'dex'),
    if (shieldBonus != null && shieldTrained) ExplainStep('shield', shieldBonus),
  ]);
}
