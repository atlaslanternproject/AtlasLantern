// COMPENDIO — dati di una SOTTOCLASSE come righe "etichetta: valore" (24/12/2026): classe,
// privilegi per livello, incantesimi sempre preparati per livello (nomi dal compendio, nessuna
// copia), liste a scelta (tipi di terra del Circolo della Terra) e scelte dei privilegi
// (stessa funzione delle classi, class_facts.dart).
// Solo lettura dei dati di tool/compendium/source/classes/scl0xx_*/ (subclass_data.dart).
import '../../l10n/app_localizations.dart';
import '../../rules/rules.dart';
import '../domain/compendium_entry.dart';
import 'class_facts.dart';
import 'equipment_facts.dart';

List<(String, String)> subclassFacts(AppLocalizations l10n, CompendiumEntry e, String lang, EntryName nameOf) {
  final s = SubclassData.fromData(e.data);
  if (s == null) return const [];
  String names(List<String> ids) => ids.map((id) => nameOf(id) ?? id).join(', ');
  String local(Map<String, String> n, String code) => n[lang] ?? n['en'] ?? code;
  final levels = (s.features.map((f) => f.level).toSet().toList()..sort());
  String optionName(ClassOption o) => local(o.name, o.code);
  String featureName(String code, [int? level]) {
    final f = s.features.where((f) => f.code == code && f.level == level).firstOrNull ?? s.features.where((f) => f.code == code).firstOrNull;
    return f == null ? code : local(f.name, code);
  }

  String byLevel(Map<int, List<String>> m) =>
      [for (final k in (m.keys.toList()..sort())) l10n.compSubclassSpellLevel(k, names(m[k]!))].join('; ');
  return [
    (l10n.compTypeName('class'), nameOf(s.classId) ?? s.classId),
    // 29/12/2026: sottoclasse che lancia incantesimi da sola (kind "third": un terzo di incantatore).
    if (e.data['spellcasting'] case final Map sc)
      (l10n.compSubclassCasting, l10n.compSubclassCastingKind('${sc['kind']}', l10n.ruleAbilityName('${sc['ability']}'))),
    for (final level in levels)
      (l10n.compSubclassFeaturesAt(level), s.features.where((f) => f.level == level).map((f) => local(f.name, f.code)).join(', ')),
    if (s.spells.isNotEmpty) (l10n.compSubclassSpells, byLevel(s.spells)),
    for (final o in s.spellOptions) (local(o.name, o.code), byLevel(o.spells)),
    for (final ch in s.choices) (l10n.compClassChoice(featureName(ch.feature, ch.level), ch.level), classChoiceText(l10n, ch, optionName, lang, nameOf: nameOf, featureName: featureName)),
  ];
}
