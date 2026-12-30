// REG093 — Combattere sott'acqua (cartella: combattimento).
// Regola: attacco in mischia con un'arma: svantaggio se non hai Velocità di nuotare, salvo che l'arma faccia danni perforanti. Attacco a distanza con un'arma: oltre la gittata normale manca sempre, entro la normale ha svantaggio. Tutto ciò che è sott'acqua ha resistenza ai danni da fuoco.
// Fonte: SRD 5.2.1 p. 16 (inglese).
// Esempio: spada lunga senza Velocità di nuotare → svantaggio; lancia → normale.
// Test: test/rules/combattimento/reg093_combattere_sott_acqua_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg093Info =
    RuleInfo(code: 'REG093', folder: 'combattimento', file: 'reg093_combattere_sott_acqua', srdPage: 16);

/// Esito di un attacco con un'arma sott'acqua.
enum UnderwaterAttack { normal, disadvantage, autoMiss }

/// Attacco in mischia con un'arma sott'acqua.
UnderwaterAttack underwaterMelee({required bool hasSwimSpeed, required bool piercing}) =>
    hasSwimSpeed || piercing ? UnderwaterAttack.normal : UnderwaterAttack.disadvantage;

/// Attacco a distanza con un'arma sott'acqua.
UnderwaterAttack underwaterRanged({required int distanceFt, required int normalRangeFt}) =>
    distanceFt > normalRangeFt ? UnderwaterAttack.autoMiss : UnderwaterAttack.disadvantage;

/// Sott'acqua tutto ha resistenza al fuoco.
const bool underwaterFireResistance = true;
