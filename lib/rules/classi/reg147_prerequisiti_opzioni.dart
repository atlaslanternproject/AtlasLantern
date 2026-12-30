// REG147 — Prerequisiti delle opzioni di classe (cartella: classi).
// Regola: un'opzione con un prerequisito (Suppliche occulte) si prende solo se lo si soddisfa:
//   livello nella classe, un'altra supplica già presa, un trucchetto da warlock che infligge danni.
//   La stessa opzione non si prende due volte, salvo che lo dica il testo ("Ripetibile").
// Fonte: SRD 5.2.1 p. 71 (inglese), Warlock → Eldritch Invocations → Prerequisites.
// Esempio: Warlock di 1° livello → Patto del tomo sì, Vista del diavolo (2° livello) no;
//   Lama assetata con il 5° livello ma senza Patto della lama → no.
// Dati: choices[].options[].prerequisite {level?, invocation?, cantrip?} (class_choice.dart).
// Test: test/rules/classi/reg147_prerequisiti_opzioni_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'class_choice.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg147Info = RuleInfo(code: 'REG147', folder: 'classi', file: 'reg147_prerequisiti_opzioni', srdPage: 71);

/// Si può prendere [option] al [level] della classe? [taken] = opzioni già prese; [cantripKinds]
/// = tipi di trucchetti posseduti ('damage', 'attackDamage'). Un prerequisito che l'app non
/// conosce non blocca: decide il DM.
bool optionAllowed(ClassOption option, int level, {Set<String> taken = const {}, Set<String> cantripKinds = const {}}) {
  final p = option.prerequisite;
  if (p == null) return true;
  final minLevel = (p['level'] as num?)?.toInt() ?? 0;
  if (level < minLevel) return false;
  if (p['invocation'] is String && !taken.contains(p['invocation'])) return false;
  if (p['cantrip'] is String && !cantripKinds.contains(p['cantrip'])) return false;
  return true;
}
