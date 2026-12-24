// COMPENDIO — dati di una CLASSE come righe "etichetta: valore" (24/12/2026): Dado Vita,
// punti ferita (REG065), caratteristica primaria, tiri salvezza, abilità, armi, armature,
// strumenti, equipaggiamento A/B (C), livello della sottoclasse, incantesimi (caratteristica
// e tipo di incantatore), una riga per scelta di un privilegio (Ordine divino…). I privilegi livello per livello sono nella tabella
// (class_level_table.dart). Solo lettura dei dati di tool/compendium/source/classes/;
// nomi delle voci collegate da [nameOf] (se una voce non è visibile resta il codice).
// Se una riga è sbagliata: guardare prima i dati della voce, poi class_check.dart.
import '../../l10n/app_localizations.dart';
import '../../rules/rules.dart';
import '../domain/compendium_entry.dart';
import 'equipment_facts.dart';
import 'equipment_option_text.dart';

/// Primo carattere in maiuscolo (le parti delle liste sono in minuscolo nei testi).
String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

List<(String, String)> classFacts(AppLocalizations l10n, CompendiumEntry e, String lang, EntryName nameOf) {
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
  String featureName(String code) {
    final f = c.features.where((f) => f.code == code).firstOrNull;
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
        l10n.compClassChoice(featureName(ch.feature), ch.level),
        classChoiceText(l10n, ch, optionName, lang, c: c),
      ),
  ];
}

/// Valore di una scelta: un talento di una categoria (più le opzioni in alternativa), quante
/// dalla colonna (Suppliche occulte), quante per livello (Metamagia) o un numero fisso.
/// Usata anche dalle sottoclassi (subclass_facts.dart), che non hanno colonne ([c] null).
String classChoiceText(AppLocalizations l10n, ClassChoice ch, String Function(ClassOption) optionName, String lang, {ClassData? c}) {
  final list = ch.options.map(optionName).join(', ');
  if (ch.featCategory != null) {
    final feat = l10n.compClassFeatChoice(l10n.compFeatCategory(ch.featCategory!));
    return ch.options.isEmpty ? feat : '$feat${l10n.compClassOr}${ch.options.map(optionName).join(l10n.compClassOr)}';
  }
  if (ch.countColumn != null) {
    final col = c?.column(ch.countColumn!);
    return l10n.compClassChoiceColumn(col?.name[lang] ?? col?.name['en'] ?? ch.countColumn!, list);
  }
  if (ch.countByLevel.isNotEmpty) {
    final counts = [for (final k in (ch.countByLevel.keys.toList()..sort())) l10n.compClassCountAt(ch.countByLevel[k]!, k)].join(', ');
    return l10n.compClassChoiceCounts(counts, list);
  }
  return ch.count == 1 ? l10n.compBgChoice(ch.options.map(optionName).join(' / ')) : l10n.compClassToolChoice(ch.count, list);
}
