// COMPENDIO — dati di TALENTI e BACKGROUND come righe "etichetta: valore" (24/12/2026).
// - talento (TLN): categoria, prerequisito ("4º livello o superiore, Forza / Destrezza 13
//   o superiore"), ripetibile, aumento di caratteristica ("Forza / Destrezza: +1, fino a 20");
// Solo lettura dei dati (tool/compendium/source/feats): le regole di calcolo sono in
// lib/rules/origini/. Se una riga è sbagliata, guardare prima i dati della voce.
import '../../l10n/app_localizations.dart';
import '../domain/compendium_entry.dart';

/// Nomi delle caratteristiche (AST001…) uniti da " / ".
String abilityNames(AppLocalizations l10n, List<Object?> codes) =>
    codes.map((c) => l10n.ruleAbilityName('$c')).join(' / ');

/// Prerequisito di un talento in parole; "Nessuno" se non ce n'è.
String featPrerequisiteText(AppLocalizations l10n, Map<String, Object?>? p) {
  if (p == null) return l10n.compFeatNoPrerequisite;
  final any = p['abilityAny'] as Map?;
  return [
    if (p['level'] case final num level) l10n.compFeatLevel(level.toInt()),
    if (any != null) l10n.compFeatAbilityMin(abilityNames(l10n, any['abilities'] as List), (any['min'] as num).toInt()),
    if (p['feature'] case final String f) l10n.compFeatFeature(f),
  ].join(', ');
}

/// Aumento di caratteristica di un talento; null se non ne dà.
String? featIncreaseText(AppLocalizations l10n, Map<String, Object?>? inc) {
  if (inc == null) return null;
  final max = (inc['max'] as num).toInt();
  final options = (inc['options'] as List).map((o) => (o as List).length).toList();
  if (options.contains(2)) return l10n.compFeatIncreaseSplit(max); // +2 a una o +1 a due
  final abilities = inc['abilities'] as List;
  final who = abilities.length == 6 ? l10n.compFeatIncreaseAny : abilityNames(l10n, abilities);
  return l10n.compFeatIncreaseOne(who, ((inc['options'] as List).first as List).first as int, max);
}

List<(String, String)> featFacts(AppLocalizations l10n, CompendiumEntry e) {
  final d = e.data;
  final increase = featIncreaseText(l10n, (d['abilityIncrease'] as Map?)?.cast<String, Object?>());
  return [
    (l10n.compItemCategoryLabel, l10n.compFeatCategory('${d['category']}')),
    (l10n.compFeatPrerequisite, featPrerequisiteText(l10n, (d['prerequisite'] as Map?)?.cast<String, Object?>())),
    (l10n.compFeatRepeatable, d['repeatable'] == true ? l10n.compYes : l10n.compNo),
    if (increase != null) (l10n.compFeatIncreaseLabel, increase),
  ];
}
