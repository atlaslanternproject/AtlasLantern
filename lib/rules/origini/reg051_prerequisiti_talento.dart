// REG051 — Prerequisiti di un talento (cartella: origini).
// Regola: per prendere un talento servono i suoi prerequisiti (livello, punteggio di
//   caratteristica, privilegio), a meno che un privilegio permetta di prenderlo senza.
//   L'app dice cosa manca; il DM ha l'ultima parola (solo avviso, mai blocco).
// Fonte: SRD 5.2.1 p. 87 (inglese), "Parts of a Feat" → Prerequisite.
// Esempio: Lottatore (4º livello, Forza o Destrezza 13) a livello 4 con FOR 12 e DES 14 →
//   nessun problema; a livello 3 → manca "level".
// Dati: campo data.prerequisite delle voci TLN (null = nessun prerequisito).
// Test: test/rules/origini/reg051_prerequisiti_talento_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg051Info = RuleInfo(code: 'REG051', folder: 'origini', file: 'reg051_prerequisiti_talento', srdPage: 87);

/// Prerequisiti di un talento, letti dai dati (data.prerequisite).
class FeatPrerequisite {
  const FeatPrerequisite({this.level, this.abilityAny = const {}, this.abilityMin, this.feature});

  /// Livello minimo del personaggio (es. 4, 19).
  final int? level;

  /// Basta UNA di queste caratteristiche con almeno [abilityMin] (es. Forza o Destrezza 13).
  final Set<Ast> abilityAny;
  final int? abilityMin;

  /// Privilegio richiesto: 'fightingStyle' o 'spellcasting'.
  final String? feature;

  static FeatPrerequisite fromData(Object? raw) {
    if (raw is! Map) return const FeatPrerequisite();
    final any = raw['abilityAny'] as Map?;
    return FeatPrerequisite(
      level: (raw['level'] as num?)?.toInt(),
      abilityAny: {for (final c in (any?['abilities'] as List?) ?? const []) ?Ast.byCode('$c')},
      abilityMin: (any?['min'] as num?)?.toInt(),
      feature: raw['feature'] as String?,
    );
  }
}

/// Cosa manca per prendere il talento: 'level', 'ability', 'feature' (vuoto = tutto a posto).
/// [features] = privilegi del personaggio ('fightingStyle', 'spellcasting').
List<String> missingFeatPrerequisites(
  FeatPrerequisite p, {
  required int level,
  required Map<Ast, int> scores,
  Set<String> features = const {},
}) => [
  if (p.level != null && level < p.level!) 'level',
  if (p.abilityMin != null && !p.abilityAny.any((a) => (scores[a] ?? 0) >= p.abilityMin!)) 'ability',
  if (p.feature != null && !features.contains(p.feature)) 'feature',
];
