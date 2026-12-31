// Tiro dei dadi UNICO per tutta l'app (03/12/2026): ogni pulsante che tira un
// dado chiama rollDice, così valgono ovunque le stesse regole:
// - [physical] scelto nel tiro (pulsante "Dado fisico"); se null vale la modalità
//   di Gameplay (manuale = dado fisico, automatico = tira l'app);
// - dado fisico: il giocatore scrive il numero (manual_roll_popup.dart);
// - vibrazione secondo Notifiche > Vibrazione (04/12/2026): schema "critico",
//   "fallimento critico" o "conferme e pulsanti" (core/feedback/atlas_haptics.dart);
// - il tiro va nello storico sul dispositivo (roll_history_provider.dart).
// - Motore di base (08/12/2026): [mode] vantaggio/svantaggio (due d20; con il dado
//   fisico si scrivono entrambi) e [dc] facoltativa, anche nascosta ([dcHidden]).
// Restituisce la voce del tiro, o null se il giocatore annulla.
// 28/12/2026 (mockup, regola 4 di Yato): [rollsWithRealDice] è l'UNICO punto che decide il modo
// di tiro, per OGNI pulsante "Tira" (anche i dadi della carta di un incantesimo e il prototipo):
// Automatico = tira Atlas, Manuale = si scrive il dado vero e Atlas somma i modificatori. Mai
// chiesto ogni volta. test/dice_roll_source_test.dart fallisce se un pulsante nuovo lo salta.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/dice/dice_provider.dart';
import '../../../../../core/dice/dice_roll_result.dart';
import '../../../../../core/dice/dice_service.dart';
import '../../../../../rules/rules.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../domain/roll_history_entry.dart';
import '../../../../../core/feedback/atlas_haptics.dart';
import '../../../domain/feedback_settings.dart';
import '../../../provider/feedback_provider.dart';
import '../../../provider/roll_history_provider.dart';
import '../../../provider/settings_provider.dart';
import '../../../../achievements/domain/achievement.dart';
import '../../../../achievements/provider/achievements_provider.dart';
import 'manual_roll_popup.dart';

/// true = Manuale in Torre > Gameplay: il giocatore tira i suoi dadi e scrive il risultato.
bool rollsWithRealDice(WidgetRef ref) => ref.read(settingsControllerProvider) == DiceMode.manual;

/// Totali di più gruppi di dadi ([groups]: quanti dadi e quante facce) con i dadi VERI: un
/// pop-up per gruppo, si scrive il totale (es. 8d6: da 8 a 48). null = il giocatore annulla.
Future<List<int>?> askRealDiceTotals(BuildContext context, List<(int, int)> groups) async {
  final totals = <int>[];
  for (final (count, sides) in groups) {
    final dice = DiceType.values.firstWhere((t) => t.sides == sides, orElse: () => DiceType.d20);
    final value = await showManualRollPopup(context, dice, count: count);
    if (value == null || !context.mounted) return null;
    totals.add(value);
  }
  return totals;
}

/// Totale di [count] dadi da [sides] (cure, pozioni) secondo Torre > Gameplay; null = annullato.
Future<int?> rollTotal(BuildContext context, WidgetRef ref, int count, int sides) async {
  if (rollsWithRealDice(ref)) return (await askRealDiceTotals(context, [(count, sides)]))?.first;
  final service = ref.read(diceServiceProvider), type = DiceType.values.firstWhere((t) => t.sides == sides);
  return [for (var i = 0; i < count; i++) service.roll(type).naturalRoll].fold<int>(0, (a, b) => a + b);
}

Future<RollHistoryEntry?> rollDice(
  BuildContext context,
  WidgetRef ref,
  DiceType dice, {
  int modifier = 0,
  bool? physical,
  RollMode mode = RollMode.normal,
  int? dc,
  bool dcHidden = false,
}) async {
  final usePhysical = physical ?? rollsWithRealDice(ref);
  final DiceRollResult result;
  if (usePhysical) {
    final effective = dice == DiceType.d20 ? mode : RollMode.normal;
    final values = <int>[];
    for (var i = 0; i < d20Count(effective); i++) {
      final value = await showManualRollPopup(context, dice);
      if (value == null || !context.mounted) return null;
      values.add(value);
    }
    result = DiceService.fromDice(dice, values,
        modifier: modifier, mode: effective, dc: dc, dcHidden: dcHidden);
  } else {
    result = ref
        .read(diceServiceProvider)
        .roll(dice, modifier: modifier, mode: mode, dc: dc, dcHidden: dcHidden);
  }
  final type = result.isCritical
      ? FeedbackSettings.typeCritical
      : result.isCriticalFailure
          ? FeedbackSettings.typeFumble
          : FeedbackSettings.typeTap;
  if (ref.read(feedbackProvider).vibrates(type)) await playHaptic(type);
  final entry = RollHistoryEntry(result: result, physical: usePhysical, at: DateTime.now());
  await ref.read(rollHistoryProvider.notifier).add(entry);
  // Traguardo "Primo 20 naturale" (Q11-6): una volta sola, anche con il dado fisico.
  if (result.isCritical) await ref.read(achievementsProvider.notifier).unlock(Achievement.firstNat20);
  return entry;
}
