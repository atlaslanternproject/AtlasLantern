// REG134 — Veleni (cartella: mondo).
// Regola: quattro tipi. Contatto (resta sull'oggetto finché toccato o lavato); Ingerito (dose intera,
// il DM può ridurre l'effetto di una dose parziale); Inalato (cubo di 1,5 m, trattenere il fiato non
// serve); Ferimento (si applica con un'azione bonus, agisce con danni perforanti o taglienti).
// Raccogliere veleno da una creatura velenosa morta o Incapacitata: 1d6 minuti, poi prova di
// Intelligenza (Natura) CD 20 con il kit da avvelenatore: successo 1 dose; fallimento nulla;
// fallimento di 5 o più: subisci il veleno.
// Fonte: SRD 5.2.1 p. 197 (inglese).
// Esempio: prova 14 → fallisce di 6 → sei esposto al veleno della creatura.
// Test: test/rules/mondo/reg134_veleni_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg134Info = RuleInfo(code: 'REG134', folder: 'mondo', file: 'reg134_veleni', srdPage: 197);

/// Tipi di veleno.
enum PoisonType { contact, ingested, inhaled, injury }

/// CD per raccogliere il veleno.
const int harvestPoisonDc = 20;

/// Lato del cubo di un veleno inalato, in piedi.
const int inhaledCubeFt = 5;

/// Esito della raccolta.
enum HarvestResult { dose, nothing, exposed }

/// Esito con il totale della prova di Intelligenza (Natura).
HarvestResult harvestPoison(int checkTotal) {
  if (checkTotal >= harvestPoisonDc) return HarvestResult.dose;
  return harvestPoisonDc - checkTotal >= 5 ? HarvestResult.exposed : HarvestResult.nothing;
}

/// Il veleno da ferimento agisce solo con danni perforanti o taglienti.
bool injuryPoisonDelivered(String damageType) => damageType == 'piercing' || damageType == 'slashing';
