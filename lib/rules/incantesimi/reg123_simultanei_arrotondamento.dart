// REG123 — Effetti simultanei e arrotondamento (cartella: incantesimi).
// Regola: quando dividi o moltiplichi, arrotonda per difetto anche da mezzo in su, salvo regole
// diverse. Se più cose accadono insieme in un turno, decide l'ordine chi è di turno (giocatore o DM).
// Fonte: SRD 5.2.1 p. 187 (inglese).
// Esempio: 7 danni dimezzati → 3.
// Test: test/rules/incantesimi/reg123_simultanei_arrotondamento_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg123Info = RuleInfo(code: 'REG123', folder: 'incantesimi', file: 'reg123_simultanei_arrotondamento', srdPage: 187);

/// Divisione arrotondata per difetto (anche per i numeri negativi).
int roundDownDiv(int value, int divisor) => (value / divisor).floor();

/// Metà arrotondata per difetto.
int halfRoundDown(int value) => roundDownDiv(value, 2);

/// Chi decide l'ordine degli effetti simultanei: chi è di turno.
bool decidesSimultaneousOrder({required bool isCurrentTurn}) => isCurrentTurn;
