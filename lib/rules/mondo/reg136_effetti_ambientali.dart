// REG136 — Effetti ambientali (cartella: mondo).
// Regola: acque profonde (oltre 30 m), senza Velocità di nuotare: ogni ora TS Costituzione CD 10
// o 1 Indebolimento. Freddo estremo (−18 °C / 0 °F o meno): ogni ora TS Cos CD 10 (successo
// automatico con resistenza o immunità al freddo). Caldo estremo (38 °C / 100 °F o più) senza
// acqua potabile: ogni ora TS Cos, CD 5 la prima ora e +1 per ogni ora in più; svantaggio con
// armatura media o pesante; successo automatico con resistenza o immunità al fuoco. Acqua gelida:
// tanti minuti quanto il punteggio di Costituzione, poi ogni minuto TS Cos CD 10. Pioggia o neve
// fitta: area leggermente oscurata e svantaggio a Percezione. Alta quota (oltre 3.000 m): ogni ora
// di viaggio conta come 2. Ghiaccio scivoloso: Terreno difficile e TS Destrezza CD 10 o Prono.
// Vento forte: svantaggio agli attacchi a distanza con armi; chi vola atterra a fine turno o cade.
// Ghiaccio sottile: regge 3d10 × 10 libbre per quadrato di 3 m.
// Fonte: SRD 5.2.1 p. 195 (inglese).
// Esempio: caldo estremo, 4ª ora → CD 8.
// Test: test/rules/mondo/reg136_effetti_ambientali_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg136Info = RuleInfo(code: 'REG136', folder: 'mondo', file: 'reg136_effetti_ambientali', srdPage: 195);

/// CD comune di acque profonde, freddo estremo e acqua gelida.
const int environmentDc = 10;

/// CD del caldo estremo alla fine dell'ora [hour] (1 = prima ora).
int extremeHeatDc(int hour) => 5 + (hour < 1 ? 0 : hour - 1);

/// Successo automatico contro freddo (resistenza/immunità al freddo) o caldo (al fuoco).
bool autoSucceedsTemperature({required bool resistantOrImmune}) => resistantOrImmune;

/// Minuti in acqua gelida senza effetti: punteggio di Costituzione.
int frigidWaterSafeMinutes(int conScore) => conScore;

/// Ore di viaggio che contano ad alta quota (ognuna vale 2).
int highAltitudeTravelHours(int hours, {bool acclimated = false}) => acclimated ? hours : hours * 2;

/// Tenuta del ghiaccio sottile in libbre (3d10 già tirati × 10).
int thinIceToleranceLb(int rolled3d10) => rolled3d10 * 10;

/// Il ghiaccio si rompe se il peso supera la tenuta.
bool thinIceBreaks(int totalWeightLb, int toleranceLb) => totalWeightLb > toleranceLb;
