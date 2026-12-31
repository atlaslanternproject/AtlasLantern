// PERSONAGGI — controlli prima di salvare (F5.2, 22/12/2026).
// Gli STESSI controlli delle regole Firestore (firestore.rules, validCharacter) più quelli
// che le regole non sanno fare (ogni riga dell'inventario). Se un controllo fallisce
// l'app NON manda la modifica: la tiene e mostra un avviso (character_saver.dart),
// invece di farsela rifiutare dal server. Se cambi un limite qui, cambialo anche nelle
// regole e in test/firestore_rules/rules.test.mjs. Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';
import 'character_build_check.dart';
import 'character_limits.dart';
import 'character_story.dart';
import 'item_ids.dart';
import 'personal_item.dart';

/// Codici dei problemi (tradotti a schermo con characterProblem…).
const String problemName = 'name';
const String problemStrength = 'strength';
const String problemTooManyItems = 'too_many_items';
const String problemQuantity = 'quantity';
const String problemCoins = 'coins';
const String problemItemId = 'item_id';
const String problemContainer = 'container';
const String problemPersonal = 'personal';

/// Problemi del personaggio [c]; vuoto se si può salvare.
List<String> validateCharacter(Character c) {
  final problems = <String>{};
  if (c.base.name.length > maxCharacterNameLength) problems.add(problemName);
  if (!isValidAbilityScore(c.base.strength)) problems.add(problemStrength);
  // Schema 2 (26/12/2026): i 6 punteggi e la costruzione (character_build_check.dart).
  problems.addAll(abilityProblems(c.base.abilities));
  problems.addAll(buildProblems(c.base.build));
  problems.addAll(storyProblems(c.base.story));
  problems.addAll(stateProblems(c.play.state));
  if (c.play.items.length > maxInventoryItems) problems.add(problemTooManyItems);
  for (final v in c.play.purse.values) {
    if (v < 0 || v > maxCoinsPerType) problems.add(problemCoins);
  }
  for (final e in c.play.items.entries) {
    if (!isValidItemId(e.key)) problems.add(problemItemId);
    if (e.value.quantity < 1 || e.value.quantity > maxItemQuantity) problems.add(problemQuantity);
    if (e.value.personal case final p? when !isValidPersonal(p)) problems.add(problemPersonal);
    final box = e.value.containerId;
    if (box != null && (box == e.key || !c.play.items.containsKey(box))) problems.add(problemContainer);
  }
  return problems.toList();
}
