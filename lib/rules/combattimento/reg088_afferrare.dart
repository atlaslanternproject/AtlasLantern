// REG088 — Afferrare e sfuggire (cartella: combattimento).
// Regola: la presa dà la condizione Afferrato. Serve una mano libera (o la parte del corpo indicata), una sola creatura per mano. Per sfuggire, chi è afferrato usa l'azione per una prova di Forza (Atletica) o Destrezza (Acrobazia) contro la CD di fuga. La presa finisce anche se chi afferra è Incapacitato o se la distanza supera la portata della presa; chi afferra può lasciare quando vuole. Trascinare chi è afferrato costa 1 m in più per metro, salvo che sia Minuscolo o di due o più taglie più piccolo.
// Fonte: SRD 5.2.1 p. 182 (inglese).
// Esempio: CD di fuga 13: Atletica 14 → libero.
// Test: test/rules/combattimento/reg088_afferrare_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg088Info = RuleInfo(code: 'REG088', folder: 'combattimento', file: 'reg088_afferrare', srdPage: 182);

/// Sfuggire alla presa: la prova raggiunge la CD di fuga.
bool escapesGrapple(int checkTotal, int escapeDc) => checkTotal >= escapeDc;

/// Costo del movimento di chi trascina: doppio, salvo bersaglio Minuscolo o di due taglie più piccolo.
int dragMovementCost(int feet, {required CreatureSize grappler, required CreatureSize target}) =>
    target == CreatureSize.tiny || target.index <= grappler.index - 2 ? feet : feet * 2;
