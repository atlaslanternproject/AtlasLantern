// CREAZIONE — TUTTE le scelte del 1° livello, dai dati di classe, background, specie, lingue e
// incantesimi (30/12/2026). Un passo mostra e controlla solo ciò che trova qui: se manca una
// scelta, è qui (o nei dati della voce) che va cercata. L'ordine è quello dei passi: se due
// scelte danno la stessa cosa, si rifà quella che viene dopo (creation_view.dart).
// Regole: REG054, REG060, REG066, REG067, REG068, REG069, REG051, REG146, REG147. Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';
import 'creation_draft.dart';
import 'creation_feat_choices.dart';
import 'creation_options.dart';
import 'creation_steps.dart';

/// Livello di partenza della creazione guidata (scelta di Yato: sempre dal 1°).
const int creationLevel = 1;

/// Opzioni di classe scelte nella bozza, con ciò che danno (es. Protettore, Patto del tomo).
List<ClassOption> pickedOptions(CreationDraft d, ClassData cls) => [
      for (final ch in cls.choices)
        if (ch.stored && ch.level <= creationLevel)
          for (final o in ch.options)
            if (d.picks('class.${classChoiceKey(ch)}').contains(o.code)) o,
    ];

/// Tutto ciò che danno privilegi e opzioni scelte al 1° livello.
List<ClassGrant> classGrantsNow(CreationDraft d, ClassData cls) => [
      for (final g in cls.grants) if (g.level <= creationLevel) g,
      for (final o in pickedOptions(d, cls)) o.grants,
    ];

List<CreationChoice> _classChoices(CreationDraft d, CreationCatalog c, CompendiumEntry e, ClassData cls, Set<String> skills) {
  const step = CreationStep.classe;
  final out = <CreationChoice>[];
  final sk = classSkillChoice(e, c.ofType('skill'));
  if (sk.count > 0) {
    out.add(CreationChoice(id: 'classSkills', step: step, source: GrantSource.classe, kind: ChoiceKind.skill, count: sk.count, from: sk.from));
  }
  final tools = e.data['tools'] as Map?;
  if (tools?['category'] case final cat?) {
    out.add(CreationChoice(
        id: 'class.${choiceKey('tools', 1)}', step: step, source: GrantSource.classe, kind: ChoiceKind.tool,
        count: (tools!['count'] as num? ?? 1).toInt(),
        from: {for (final x in cat is List ? cat : [cat]) ...c.toolsOf('$x')}.toList()));
  }
  final trained = [...cls.weapons, for (final g in classGrantsNow(d, cls)) ...g.weapons];
  for (final ch in cls.choices) {
    final count = ch.stored ? choiceCountAt(cls, ch, creationLevel) : 0;
    if (count < 1) continue;
    final id = 'class.${classChoiceKey(ch)}';
    final title = cls.features.where((f) => f.code == ch.feature).firstOrNull?.name ?? const <String, String>{};
    final picks = d.picks(id);
    final (kind, from) = switch (ch) {
      _ when ch.featCategory != null => (ChoiceKind.feat, featsOf(c, ch.featCategory!, features: {ch.featCategory!})),
      _ when ch.options.isNotEmpty => (ChoiceKind.option, [
          for (final o in ch.options) if (optionAllowed(o, creationLevel, taken: {...picks}..remove(o.code))) o.code,
        ]),
      ClassChoice(pick: 'expertise') => (ChoiceKind.expertise, [for (final s in c.idsOf('skill')) if (skills.contains(s)) s]),
      ClassChoice(pick: 'skill') => (ChoiceKind.skill, ch.from.isNotEmpty ? ch.from : c.idsOf('skill')),
      ClassChoice(pick: 'language') => (ChoiceKind.language, c.idsOf('language')),
      ClassChoice(pick: 'weaponMastery') => (ChoiceKind.weapon, [
          for (final w in c.ofType('weapon'))
            if (isWeaponProficient(trained, w.data) && (ch.attackKind == null || w.data['attackKind'] == ch.attackKind)) w.id,
        ]),
      _ => (ChoiceKind.option, ch.from),
    };
    if (from.isEmpty) continue;
    out.add(CreationChoice(id: id, step: step, source: GrantSource.privilegio, kind: kind, count: count, from: from, title: title, optionNames: {for (final o in ch.options) o.code: o.name}));
    if (kind == ChoiceKind.feat) {
      for (final f in picks) {
        if (c.entry(f, 'feat') case final feat?) out.addAll(featChoices(feat, '${id}_', step, d, c));
      }
    }
    for (final o in ch.options.where((o) => picks.contains(o.code) && from.contains(o.code))) {
      for (final p in o.grants.picks) {
        out.add(CreationChoice(
            id: 'class.${choiceKey(o.code, ch.level, pick: p.level == 0 ? 'cantrip' : 'spell', spellLevel: p.level == 0 ? null : p.level)}',
            step: step, source: GrantSource.privilegio, kind: p.level == 0 ? ChoiceKind.cantrip : ChoiceKind.spell,
            count: p.count, from: c.spells(p.level, list: p.list, ritual: p.ritual), title: o.name));
      }
    }
  }
  return out;
}

/// Talenti visibili della categoria [category] che si possono prendere al 1° livello (REG051).
List<String> featsOf(CreationCatalog c, String category, {Set<String> features = const {}}) => [
      for (final f in c.ofType('feat'))
        if (f.data['category'] == category &&
            creationUnusable(f).isEmpty &&
            missingFeatPrerequisites(FeatPrerequisite.fromData(f.data['prerequisite']), level: creationLevel, scores: const {}, features: features).isEmpty)
          f.id,
    ];

List<CreationChoice> _backgroundChoices(CreationDraft d, CreationCatalog c, CompendiumEntry bg) {
  const step = CreationStep.background;
  final tools = backgroundToolChoice(bg);
  final feat = c.entry(backgroundFeat(bg), 'feat');
  return [
    if (tools.length > 1)
      CreationChoice(id: 'bgTool', step: step, source: GrantSource.background, kind: ChoiceKind.tool, count: 1, from: tools),
    if (feat != null) ...featChoices(feat, 'bgFeat.', step, d, c, fixedList: backgroundFeatList(bg)),
  ];
}

List<CreationChoice> _speciesChoices(CreationDraft d, CreationCatalog c, CompendiumEntry sp, SpeciesData data) {
  const step = CreationStep.specie;
  final s = speciesChoices(sp, c.ofType('skill'));
  CreationChoice one(String id, ChoiceKind kind, List<String> from, {Map<String, Map<String, String>> names = const {}}) =>
      CreationChoice(id: id, step: step, source: GrantSource.specie, kind: kind, count: 1, from: from, optionNames: names);
  final category = [for (final t in data.traits) if (t.level <= creationLevel) (t.raw['feat'] as Map?)?['category']].nonNulls.firstOrNull;
  final feat = c.entry(d.picks('species.feat').firstOrNull, 'feat');
  return [
    if (s.sizes.isNotEmpty) one('speciesSize', ChoiceKind.option, s.sizes),
    if (s.options.isNotEmpty)
      one('speciesOption', ChoiceKind.option, s.options, names: {
        for (final o in data.options) if (o.raw['name'] case final Map n) o.code: {for (final e in n.entries) '${e.key}': '${e.value}'},
      }),
    if (s.spellAbility.isNotEmpty) one('speciesSpellAbility', ChoiceKind.ability, s.spellAbility),
    if (s.skills case final skills?) one('speciesSkill', ChoiceKind.skill, skills),
    if (category != null) one('species.feat', ChoiceKind.feat, featsOf(c, '$category')),
    if (category != null && feat != null) ...featChoices(feat, 'speciesFeat.', step, d, c),
  ];
}

List<CreationChoice> _spellChoices(CreationDraft d, CreationCatalog c, CompendiumEntry e, ClassData cls) {
  if (cls.spellcasting == null) return const [];
  const step = CreationStep.incantesimi;
  final list = classSpellListCode(e.slug);
  final spells = [for (var l = 1; l <= highestSpellLevel(cls, creationLevel); l++) ...c.spells(l, list: list)];
  CreationChoice choice(String id, ChoiceKind kind, int count, List<String> from) =>
      CreationChoice(id: id, step: step, source: GrantSource.classe, kind: kind, count: count, from: from);
  final cantrips = cantripsKnown(cls, creationLevel), prepared = preparedSpells(cls, creationLevel), book = spellbookSpells(cls, creationLevel);
  return [
    if (cantrips > 0) choice('cantrips', ChoiceKind.cantrip, cantrips, c.spells(0, list: list)),
    if (book > 0) choice('book', ChoiceKind.spell, book, spells),
    if (prepared > 0) choice('prepared', ChoiceKind.spell, prepared, book > 0 ? [for (final s in spells) if (d.book.contains(s)) s] : spells),
  ];
}

/// Tutte le scelte della bozza, nell'ordine dei passi. [skills] = abilità possedute (Maestria).
List<CreationChoice> creationChoices(CreationDraft d, CreationCatalog c, {Set<String> skills = const {}}) {
  final cls = c.entry(d.classId, 'class'), bg = c.entry(d.backgroundId, 'background'), sp = c.entry(d.speciesId, 'species');
  final classData = cls == null ? null : c.classData(cls.id), speciesData = sp == null ? null : c.speciesData(sp.id);
  return [
    if (cls != null && classData != null) ..._classChoices(d, c, cls, classData, skills),
    if (bg != null) ..._backgroundChoices(d, c, bg),
    if (sp != null && speciesData != null) ..._speciesChoices(d, c, sp, speciesData),
    CreationChoice(id: 'languages', step: CreationStep.lingue, source: GrantSource.lingue, kind: ChoiceKind.language, count: startingLanguagePicks, from: [
      for (final l in c.ofType('language')) if (isStartingLanguageChoice(l.data)) l.id,
    ]),
    if (cls != null && classData != null) ..._spellChoices(d, c, cls, classData),
  ];
}
