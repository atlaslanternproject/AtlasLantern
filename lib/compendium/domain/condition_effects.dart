// COMPENDIO → MOTORE: effetti delle condizioni presi dal pacchetto (08/12/2026).
// Il motore (lib/rules/conditions.dart) conosce i codici; i dati di quali effetti
// ha ogni condizione stanno nel compendio. Questo file li collega.
// Solo Dart puro.
import '../../rules/advantage.dart';
import '../../rules/conditions.dart';
import '../../rules/d20_test.dart';
import 'compendium_entry.dart';

/// Effetti di ogni condizione dalle voci di tipo 'condition' (codici sconosciuti saltati).
Map<Condition, List<String>> conditionEffectsFrom(Iterable<CompendiumEntry> entries) {
  final out = <Condition, List<String>>{};
  for (final e in entries.where((e) => e.type == 'condition')) {
    final c = Condition.values.where((c) => c.name == e.data['code']).firstOrNull;
    if (c != null) out[c] = [for (final x in (e.data['effects'] as List? ?? const [])) '$x'];
  }
  return out;
}

/// Modalità finale di una prova: quella scelta + vantaggi/svantaggi delle condizioni.
RollMode modeWithConditions(
  RollMode chosen,
  Set<Condition> active,
  Map<Condition, List<String>> effectsOf, {
  D20TestKind kind = D20TestKind.check,
}) {
  final fx = d20Effect(activeEffects(active, effectsOf), kind);
  return resolveRollMode(
    advantageSources: fx.advantage + (chosen == RollMode.advantage ? 1 : 0),
    disadvantageSources: fx.disadvantage + (chosen == RollMode.disadvantage ? 1 : 0),
  );
}
