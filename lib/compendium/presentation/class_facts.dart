// COMPENDIO — dati di una CLASSE come righe "etichetta: valore" (24/12/2026): Dado Vita,
// punti ferita (REG065), caratteristica primaria, tiri salvezza, abilità, armi, armature,
// strumenti, equipaggiamento A/B (C), livello della sottoclasse, incantesimi (caratteristica
// e tipo di incantatore), una riga per scelta di un privilegio (Ordine divino…). I privilegi livello per livello sono nella tabella
// (class_level_table.dart). Solo lettura dei dati di tool/compendium/source/classes/;
// nomi delle voci collegate da [nameOf] (se una voce non è visibile resta il codice).
// [optionsFeature] (scheda a linguette, 29/12/2026): quella scelta dice solo quante opzioni e
// "vedi [optionsTab]" invece dell'elenco completo, che ha già la sua linguetta.
// Se una riga è sbagliata: guardare prima i dati della voce, poi class_check.dart.
import '../../l10n/app_localizations.dart';
import '../../rules/rules.dart';
import '../domain/compendium_entry.dart';
import 'equipment_facts.dart';
import 'equipment_option_text.dart';

/// Primo carattere in maiuscolo (le parti delle liste sono in minuscolo nei testi).
String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

List<(String, String)> classFacts(AppLocalizations l10n, CompendiumEntry e, String lang, EntryName nameOf,
    {String? optionsFeature, String? optionsTab}) {
  final d = e.data;
  final c = ClassData.fromData(d);
  if (c == null) return const [];
  String names(Object? ids, String sep) => ((ids as List?) ?? const []).map((id) => nameOf('$id') ?? '$id').join(sep);
  final primary = d['primary'] as Map;
  final skills = d['skills'] as Map;
  final skillCount = (skills['count'] as num).toInt();
  final tools = d['tools'] as Map?;
  final weapons = (d['weapons'] as List).map((w) => l10n.compClassWeapon('$w')).join(l10n.compClassAnd);
  final armor = (d['armor'] as List).map((a) => l10n.compClassArmor('$a')).join(', ');
  final equip = d['equipment'] as Map;
  final sc = c.spellcasting;
  String featureName(String code, [int? level]) {
    final f = c.features.where((f) => f.code == code && f.level == level).firstOrNull ?? c.features.where((f) => f.code == code).firstOrNull;
    return f == null ? code : f.name[lang] ?? f.name['en'] ?? code;
  }

  String optionName(ClassOption o) {
    final name = o.name[lang] ?? o.name['en'] ?? o.code;
    final level = o.prerequisite?['level'];
    return level is int ? l10n.compClassOptionLevel(name, level) : name;
  }
  return [
    (l10n.compClassHitDie, 'd${c.hitDie}'),
    (l10n.compClassHpFirst, l10n.compClassHpFirstValue(firstLevelHitPoints(c.hitDie, 0))),
    (l10n.compClassHpNext, l10n.compClassHpNextValue(c.hitDie, fixedHitPointsPerLevel(c.hitDie))),
    (l10n.compClassPrimary, names(primary['all'] ?? primary['any'], primary['all'] != null ? l10n.compClassAnd : l10n.compClassOr)),
    (l10n.compClassSaves, names(d['saves'], ', ')),
    (
      l10n.compBgSkills,
      (skills['from'] as List).isEmpty ? l10n.compClassSkillAny(skillCount) : l10n.compClassSkillChoice(skillCount, names(skills['from'], ', ')),
    ),
    (l10n.compClassWeapons, _cap(weapons)),
    (l10n.compClassArmorLabel, armor.isEmpty ? l10n.compClassNone : _cap(armor)),
    if (tools != null)
      (
        l10n.compBgTool,
        tools['ids'] != null ? names(tools['ids'], ', ') : l10n.compClassToolChoice((tools['count'] as num).toInt(), toolKindsText(l10n, tools['category'])),
      ),
    for (final k in (equip.keys.toList()..sort()))
      (l10n.compBgEquipment('$k'.toUpperCase()), equipmentOptionText(l10n, equip[k], lang, nameOf)),
    (l10n.compClassSubclass, l10n.compClassSubclassAt(c.subclassLevel)),
    if (sc != null) (l10n.compClassSpellAbility, names([sc.ability], '')),
    if (sc != null) (l10n.compClassCaster, l10n.compClassCasterKind(sc.kind.name)),
    for (final ch in c.choices)
      (
        l10n.compClassChoice(featureName(ch.feature, ch.level), ch.level),
        ch.feature == optionsFeature && optionsTab != null
            ? l10n.classChoiceSeeTab(choiceCountText(l10n, ch, c, lang), optionsTab)
            : classChoiceText(l10n, ch, optionName, lang, c: c, nameOf: nameOf, featureName: featureName),
      ),
  ];
}

/// Valore di una scelta: cosa si sceglie (elenco, talento di una categoria, Maestria, lingue…),
/// quante (numero, colonna della tabella, per livello) e quando si cambia (change, class_choice.dart).
/// Le scelte a ogni uso dicono quanti effetti insieme. Usata anche dalle sottoclassi
/// (subclass_facts.dart), che non hanno colonne ([c] null). [nameOf] dà i nomi dei codici in from.
String classChoiceText(AppLocalizations l10n, ClassChoice ch, String Function(ClassOption) optionName, String lang,
    {ClassData? c, EntryName? nameOf, String Function(String code)? featureName}) {
  final fromNames = ch.from.map((id) => nameOf?.call(id) ?? id).join(', ');
  final list = ch.options.isNotEmpty ? ch.options.map(optionName).join(', ') : fromNames;
  final colName = _columnName(ch, c, lang);
  final counts = choiceCountText(l10n, ch, c, lang);
  if (ch.change == ChoiceChange.perUse) {
    return ch.pool != null
        ? l10n.compChoicePerUsePool(list, featureName?.call(ch.pool!) ?? ch.pool!)
        : l10n.compChoicePerUse(list, counts);
  }
  return l10n.compChoiceWhen(_what(l10n, ch, optionName, list, fromNames, counts, colName), l10n.compChoiceChange(ch.change.name));
}

String _columnName(ClassChoice ch, ClassData? c, String lang) {
  final col = ch.countColumn == null ? null : c?.column(ch.countColumn!);
  return col?.name[lang] ?? col?.name['en'] ?? ch.countColumn ?? '';
}

/// Quante opzioni si scelgono: per livello, dalla colonna della tabella o un numero fisso.
String choiceCountText(AppLocalizations l10n, ClassChoice ch, ClassData? c, String lang) => ch.countByLevel.isNotEmpty
    ? [for (final k in (ch.countByLevel.keys.toList()..sort())) l10n.compClassCountAt(ch.countByLevel[k]!, '$k')].join(', ')
    : ch.countColumn != null
        ? l10n.compChoiceColumnCount(_columnName(ch, c, lang))
        : '${ch.count}';

String _what(AppLocalizations l10n, ClassChoice ch, String Function(ClassOption) optionName, String list, String fromNames, String counts, String colName) {
  if (ch.pick != null) {
    var what = l10n.compChoicePick(ch.pick!);
    if (ch.spellLevel != null) what = l10n.compChoiceSpellLevel(what, ch.spellLevel!);
    if (ch.from.isNotEmpty) what = l10n.compChoiceAmong(what, fromNames);
    return l10n.compChoicePickCount(counts, what);
  }
  if (ch.featCategory != null) {
    final feat = l10n.compClassFeatChoice(l10n.compFeatCategory(ch.featCategory!));
    return ch.options.isEmpty ? feat : '$feat${l10n.compClassOr}${ch.options.map(optionName).join(l10n.compClassOr)}';
  }
  if (ch.countColumn != null) return l10n.compClassChoiceColumn(colName, list);
  if (ch.countByLevel.isNotEmpty) return l10n.compClassChoiceCounts(counts, list);
  return ch.count == 1 ? l10n.compBgChoice(ch.options.map(optionName).join(' / ')) : l10n.compClassToolChoice(ch.count, list);
}
