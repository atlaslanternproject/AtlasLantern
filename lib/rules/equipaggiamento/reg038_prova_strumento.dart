// REG038 — Prova di caratteristica con uno strumento (cartella: equipaggiamento).
// Regola: si usa la caratteristica dello strumento; con la competenza nello strumento si
//   aggiunge il bonus di competenza; se si è competenti anche nell'abilità usata nella
//   stessa prova, si ha vantaggio. La CD è quella scritta negli usi dello strumento.
// Fonte: SRD 5.2.1 p. 93 (inglese), "Tool Proficiency".
// Esempio: Destrezza +3, competente in Arnesi da scasso, livello 1 → +5; competente anche
//   in Rapidità di mano → +5 con vantaggio.
// Test: test/rules/equipaggiamento/reg038_prova_strumento_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../tiri/reg004_vantaggio_svantaggio.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg038Info =
    RuleInfo(code: 'REG038', folder: 'equipaggiamento', file: 'reg038_prova_strumento', srdPage: 93);

/// Prova con uno strumento: bonus spiegato + vantaggio dato dalla competenza nell'abilità.
class ToolCheck {
  const ToolCheck(this.bonus, this.advantage);

  final Explained<int> bonus;

  /// true = competente sia nello strumento sia nell'abilità della prova.
  final bool advantage;

  /// Modalità del tiro da usare con le altre fonti (REG004).
  RollMode get mode => advantage ? RollMode.advantage : RollMode.normal;
}

ToolCheck toolCheck({
  required int abilityMod,
  required bool toolProficient,
  required int proficiency,
  bool skillProficient = false,
}) => ToolCheck(
  Explained.sum([
    ExplainStep('mod.ability', abilityMod),
    if (toolProficient) ExplainStep('prof', proficiency),
  ]),
  toolProficient && skillProficient,
);
