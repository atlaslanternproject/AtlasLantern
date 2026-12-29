// REG117 — Malnutrizione (cartella: pericoli).
// Regola: cibo al giorno per taglia: Minuscola 1/4 di libbra, Piccola e Media 1 libbra (circa
// mezzo kg), Grande 4, Enorme 16, Mastodontica 64. Chi mangia ma meno della metà: tiro salvezza
// su Costituzione CD 10 o 1 livello di Indebolimento. Chi non mangia nulla per 5 giorni prende
// 1 livello alla fine del 5° giorno e 1 in più ogni giorno seguente senza cibo.
// Fonte: SRD 5.2.1 p. 185 (inglese).
// Esempio: 7 giorni senza cibo → 3 livelli (5°, 6°, 7°).
// Test: test/rules/pericoli/reg117_malnutrizione_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';
import 'reg116_disidratazione.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg117Info = RuleInfo(code: 'REG117', folder: 'pericoli', file: 'reg117_malnutrizione', srdPage: 185);

/// CD del tiro salvezza su Costituzione se si mangia meno della metà.
const int malnutritionSaveDc = 10;

/// Libbre di cibo al giorno (stessa tabella dell'acqua).
double foodPoundsPerDay(CreatureSize size) => dailyNeedBySize(size);

/// Serve il tiro salvezza: ha mangiato qualcosa ma meno della metà.
bool malnutritionNeedsSave(CreatureSize size, double eatenPounds) =>
    eatenPounds > 0 && eatenPounds < foodPoundsPerDay(size) / 2;

/// Livelli automatici dopo [days] giorni consecutivi senza cibo.
int starvationExhaustion(int days) => days < 5 ? 0 : days - 4;
