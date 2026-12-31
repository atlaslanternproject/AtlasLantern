// STATO DI GIOCO — che cosa cambiano condizioni e Indebolimento nei tiri e nella velocità del
// personaggio (31/12/2026). Regole: REG013 (effetti), REG014 (d20), REG015 (velocità), REG016
// (Indebolimento: −2 per livello a ogni d20). Gli effetti stanno nei dati delle voci CND. L'app li
// applica al tiro e lo scrive; decide sempre il tavolo. Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../game_state.dart';

class StateEffects {
  StateEffects(GameState s, CreationCatalog catalog)
      : exhaustion = s.exhaustion.clamp(0, 6),
        fx = activeEffects({for (final c in s.conditions.keys) ?Condition.byCode(c)}, {
          for (final c in Condition.values)
            c: [for (final e in (catalog.byId[c.code]?.data['effects'] as List?) ?? const []) '$e'],
        });

  const StateEffects.none()
      : exhaustion = 0,
        fx = const {};

  final int exhaustion;
  final Set<String> fx;

  /// Da sommare a ogni d20 (0 o meno).
  int get d20 => exhaustionD20Penalty(exhaustion);

  /// Condizioni sul tiro per colpire. Spaventato conta sempre: se la fonte non si vede, decide il DM.
  D20ConditionEffect get attack => d20Effect(fx, D20TestKind.attack);
  D20ConditionEffect check(Ast a) => d20Effect(fx, D20TestKind.check, ability: a);
  D20ConditionEffect save(Ast a) => d20Effect(fx, D20TestKind.save, ability: a);

  /// Non può agire.
  bool get noActions => fx.contains('no.actions');

  /// Velocità con condizioni e Indebolimento.
  int speed(int feet) => speedWithConditions(feet, fx, exhaustionLevel: exhaustion);
}
