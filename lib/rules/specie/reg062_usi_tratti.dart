// REG062 — Usi dei tratti della specie e recupero (cartella: specie).
// Regola: un tratto si usa un numero di volte pari al bonus di competenza (Soffio, Esperto
//   minatore, Scarica di adrenalina, Discendenza gigantica, Gnomo delle foreste) oppure una volta
//   (Volo draconico, Forma Grande, Resistenza implacabile); gli usi tornano tutti con il riposo
//   lungo, o anche con il breve se il tratto lo dice (Scarica di adrenalina). Gli incantesimi di
//   lignaggio e retaggio dal 3º livello: uno ciascuno senza slot, di nuovo dopo un riposo lungo;
//   i trucchetti si lanciano senza limite.
// Fonte: SRD 5.2.1 pp. 84-86 (inglese), schede delle specie.
// Esempio: Orco al 5º livello → Scarica di adrenalina 3 usi, tornano con un riposo breve.
// Dati: uses ("pb" o un numero) e recharge di tratti e opzioni. Il conto degli usi è REG033.
// Test: test/rules/specie/reg062_usi_tratti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/reg003_bonus_competenza.dart';
import '../oggetti/reg033_usi_cariche.dart';
import 'species_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg062Info = RuleInfo(code: 'REG062', folder: 'specie', file: 'reg062_usi_tratti', srdPage: 84);

/// Usi massimi al livello [level] (null = senza limite).
int? speciesMaxUses(SpeciesUses u, int level) => switch (u.uses) {
      null => null,
      0 => proficiencyBonus(level),
      final n => n,
    };

/// Usi pieni di un tratto o di un'opzione (null = senza limite), da scalare con REG033.
Charges? speciesCharges(SpeciesUses u, int level) {
  final max = speciesMaxUses(u, level);
  return max == null ? null : Charges(current: max, max: max, recharge: u.recharge);
}

/// Un incantesimo della specie si lancia senza slot senza limite? Solo i trucchetti (CAN).
bool speciesSpellAtWill(String spellId) => spellId.startsWith('CAN');
