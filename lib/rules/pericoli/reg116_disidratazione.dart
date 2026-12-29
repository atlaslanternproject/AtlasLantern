// REG116 — Disidratazione (cartella: pericoli).
// Regola: acqua al giorno per taglia: Minuscola 1/4 di gallone (circa 1 litro), Piccola e Media
// 1 gallone (circa 4 litri), Grande 4, Enorme 16, Mastodontica 64 galloni. Chi beve meno della
// metà prende 1 livello di Indebolimento a fine giornata; non si toglie finché non beve la dose piena.
// Fonte: SRD 5.2.1 p. 181 (inglese).
// Esempio: Media, beve 1/4 di gallone → meno della metà → 1 livello.
// Test: test/rules/pericoli/reg116_disidratazione_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg116Info = RuleInfo(code: 'REG116', folder: 'pericoli', file: 'reg116_disidratazione', srdPage: 181);

/// Quantità al giorno per taglia, in "unità" (galloni per l'acqua, libbre per il cibo: REG117).
double dailyNeedBySize(CreatureSize size) => switch (size) {
      CreatureSize.tiny => 0.25,
      CreatureSize.small => 1,
      CreatureSize.medium => 1,
      CreatureSize.large => 4,
      CreatureSize.huge => 16,
      CreatureSize.gargantuan => 64,
    };

/// Galloni d'acqua al giorno.
double waterGallonsPerDay(CreatureSize size) => dailyNeedBySize(size);

/// Indebolimento a fine giornata se si beve meno della metà.
bool dehydrationExhaustion(CreatureSize size, double drunkGallons) =>
    drunkGallons < waterGallonsPerDay(size) / 2;
