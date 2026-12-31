// REG146 — Competenza nelle armi (cartella: equipaggiamento).
// Regola: la classe dice in quali armi si è competenti: semplici, da guerra, oppure solo quelle
//   da guerra con certe proprietà (Ladro: accurata o leggera; Monaco: leggera). Solo con la
//   competenza si aggiunge il bonus di competenza al tiro per colpire. La Padronanza d'armi al
//   1° livello si sceglie fra armi in cui si è competenti (Barbaro: solo armi da mischia).
// Fonte: SRD 5.2.1 p. 89 (inglese), "Weapon Proficiency"; tratti di base e "Weapon Mastery" delle classi.
// Esempio: Ladro con "semplici + da guerra accurate o leggere" → stocco sì, spadone no.
// Dati: data.weapons della classe; data.weaponCategory e data.properties delle armi (WPP…).
// Test: test/rules/equipaggiamento/reg146_competenza_armi_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg146Info =
    RuleInfo(code: 'REG146', folder: 'equipaggiamento', file: 'reg146_competenza_armi', srdPage: 89);

/// Proprietà delle armi che contano qui (codici WPP).
const String finesseProperty = 'WPP002';
const String lightProperty = 'WPP004';
const String heavyProperty = 'WPP003';
const String twoHandedProperty = 'WPP009';

/// Competente nell'arma con dati [weapon] avendo le categorie [trained]
/// ("simple", "martial", "martialFinesseOrLight", "martialLight").
bool isWeaponProficient(Iterable<String> trained, Map weapon) {
  final category = weapon['weaponCategory'];
  final properties = (weapon['properties'] as List?) ?? const [];
  // Le proprietà possono essere codici o oggetti con il codice in 'id'.
  bool has(String code) => properties.any((p) => p == code || (p is Map && p['id'] == code));
  if (category == 'simple') return trained.contains('simple');
  if (category != 'martial') return false;
  return trained.contains('martial') ||
      (trained.contains('martialLight') && has(lightProperty)) ||
      (trained.contains('martialFinesseOrLight') && (has(finesseProperty) || has(lightProperty)));
}
