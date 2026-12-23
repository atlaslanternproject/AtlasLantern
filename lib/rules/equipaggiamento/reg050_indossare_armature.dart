// REG050 — Indossare e togliere un'armatura (cartella: equipaggiamento).
// Regola: armatura leggera 1 minuto per indossarla o toglierla; media 5 minuti per
//   indossarla e 1 per toglierla; pesante 10 e 5; scudo con l'azione di Utilizzo.
// Fonte: SRD 5.2.1 p. 92 (inglese), titoli della tabella Armor.
// Esempio: Armatura a piastre → 10 minuti per indossarla, 5 per toglierla.
// Test: test/rules/equipaggiamento/reg050_indossare_armature_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg050Info =
    RuleInfo(code: 'REG050', folder: 'equipaggiamento', file: 'reg050_indossare_armature', srdPage: 92);

/// Categorie (codici stabili = data.armorCategory nel compendio).
enum ArmorCategory { light, medium, heavy, shield }

/// Minuti per indossare e togliere; (0, 0) = azione di Utilizzo (scudo).
({int don, int doff}) armorDonDoffMinutes(ArmorCategory c) => switch (c) {
  ArmorCategory.light => (don: 1, doff: 1),
  ArmorCategory.medium => (don: 5, doff: 1),
  ArmorCategory.heavy => (don: 10, doff: 5),
  ArmorCategory.shield => (don: 0, doff: 0),
};
