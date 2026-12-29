// REG092 — Combattere in sella (cartella: combattimento).
// Regola: una creatura consenziente, di almeno una taglia più grande del cavaliere e con un corpo adatto, può fare da cavalcatura. Salire o scendere (entro 1,5 m) costa metà della tua Velocità, per difetto. Una cavalcatura addestrata e controllata prende la tua Iniziativa e ha solo Scatto, Disimpegno e Schivata; una indipendente agisce da sola. Se un effetto sposta la cavalcatura contro la sua volontà, o tu o lei cadete Proni, tiro salvezza su Destrezza CD 10 o cadi Prono entro 1,5 m.
// Fonte: SRD 5.2.1 p. 15 (inglese).
// Esempio: Velocità 9 m → salire costa 4,5 m.
// Test: test/rules/combattimento/reg092_combattere_in_sella_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg092Info =
    RuleInfo(code: 'REG092', folder: 'combattimento', file: 'reg092_combattere_in_sella', srdPage: 15);

/// CD del tiro salvezza su Destrezza per non cadere di sella.
const int fallOffMountDc = 10;

/// Movimento speso per salire o scendere: metà Velocità, per difetto.
int mountCost(int speedFt) => speedFt ~/ 2;

/// Può fare da cavalcatura: almeno una taglia più grande del cavaliere (il corpo adatto lo dice il DM).
bool canBeMount(CreatureSize rider, CreatureSize mount) => mount.index >= rider.index + 1;
