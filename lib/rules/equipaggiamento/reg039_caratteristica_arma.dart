// REG039 — Caratteristica di un attacco con un'arma (cartella: equipaggiamento).
// Regola: arma da mischia → Forza; arma a distanza → Destrezza; arma accurata → a scelta
//   Forza o Destrezza, la stessa per tiro per colpire e danni; arma da mischia lanciata
//   (proprietà lancio) → la stessa caratteristica che si userebbe in mischia.
// Fonte: SRD 5.2.1 pp. 89-90 (inglese), "Finesse" e "Thrown"; mischia/distanza p. 89.
// Esempio: Pugnale (accurata) con FOR +1 e DES +3 → Destrezza +3 (consigliata la più alta;
//   chi gioca può scegliere l'altra).
// Test: test/rules/equipaggiamento/reg039_caratteristica_arma_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg039Info =
    RuleInfo(code: 'REG039', folder: 'equipaggiamento', file: 'reg039_caratteristica_arma', srdPage: 89);

/// Caratteristiche ammesse per l'attacco: la prima è quella consigliata (la più alta).
/// [melee] = arma da mischia (anche se lanciata); [finesse] = proprietà accurata.
List<Ast> weaponAbilities({required bool melee, required bool finesse, required int strMod, required int dexMod}) {
  if (finesse) return dexMod > strMod ? const [Ast.dex, Ast.str] : const [Ast.str, Ast.dex];
  return melee ? const [Ast.str] : const [Ast.dex];
}
