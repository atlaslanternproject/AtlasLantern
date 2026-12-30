// SALI DI LIVELLO — dalla bozza della salita al personaggio salito (30/12/2026). Cambia SOLO la
// costruzione (`base.build`): borsa, storia, nome e punteggi di partenza restano com'erano. Le
// scelte nuove si aggiungono a quelle salvate; le sostituite escono. Ciò che il personaggio aveva
// oltre o sotto le regole resta com'è: l'app non corregge (decide il DM). Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_choice.dart';
import '../character.dart';
import '../character_scores.dart';
import 'level_up_slots.dart';
import 'level_up_view.dart';

CharacterBuild _with(CharacterBuild b, {required List<ClassPick> classes, List<FeatPick>? feats, SpellPicks? spells}) => CharacterBuild(
      abilityMethod: b.abilityMethod,
      species: b.species,
      background: b.background,
      languages: b.languages,
      classes: classes,
      feats: feats ?? b.feats,
      spells: spells ?? b.spells,
      classEquipment: b.classEquipment,
      backgroundEquipment: b.backgroundEquipment,
      overrides: b.overrides,
    );

List<ClassPick> _classes(LevelUpView v, {required Map<String, List<String>> choices, List<int>? hp}) => [
      for (final (i, c) in v.base.build.classes.indexed)
        i != v.index ? c : ClassPick(c.id, level: v.level, subclass: v.subclassId, skills: c.skills, hp: hp ?? c.hp, choices: choices),
    ];

List<String> _swapped(LevelUpView v, String slot, List<String> now) {
  final gone = [...v.left(slot)];
  return [for (final x in now) if (!gone.remove(x)) x];
}

List<FeatPick> _keptFeats(LevelUpView v) {
  final gone = [for (final s in v.swaps) if (s.choice?.featCategory != null) ...v.left(s.slot)];
  return [for (final f in v.base.build.feats) if (f.source != FeatSource.classFeature || !gone.remove(f.id)) f];
}

Map<String, List<String>> _keptChoices(LevelUpView v) => {
      for (final MapEntry(:key, :value) in v.pick.choices.entries)
        // Con un'opzione lasciata vanno via anche le sue scelte interne (Patto del tomo).
        if (!v.swaps.any((s) => s.choice != null && v.left(s.slot).any((x) => key.startsWith('${x}_'))))
        key: _swapped(v, v.swaps.where((s) => s.choice != null && classChoiceKey(s.choice!) == key).firstOrNull?.slot ?? '', value),
    };

SpellPicks _keptSpells(LevelUpView v) => SpellPicks(
      cantrips: _swapped(v, 'cantrips', v.base.build.spells.cantrips),
      prepared: _swapped(v, 'prepared', v.base.build.spells.prepared),
      book: v.base.build.spells.book,
    );

/// Il personaggio salito SENZA le scelte nuove (serve a sapere che cosa ha già).
CharacterBase risenBase(LevelUpView v) =>
    v.base.copyWith(build: _with(v.base.build, classes: _classes(v, choices: _keptChoices(v)), feats: _keptFeats(v), spells: _keptSpells(v)));

/// Il personaggio salito con tutte le scelte; [die] = risultato del Dado Vita (null = valore fisso).
CharacterBase result(LevelUpView v, {int? die}) {
  final d = v.draft, b = v.base.build;
  final choices = _keptChoices(v), feats = _keptFeats(v), kept = _keptSpells(v);

  /// Le scelte interne di un talento, con il prefisso tolto.
  FeatPick feat(String id, String prefix, {Map<String, List<String>> more = const {}}) => FeatPick(id, source: FeatSource.classFeature, level: v.characterLevel, choices: {
        for (final c in v.choices)
          if (c.id.startsWith(prefix) && d.picks(c.id).isNotEmpty) c.id.substring(prefix.length): d.picks(c.id),
        ...more,
      });

  for (final c in v.choices) {
    final slot = c.id.startsWith('in.') ? c.id.substring(3) : c.id;
    if (!slot.startsWith('class.') && !slot.startsWith('sub.')) continue;
    // Le scelte interne di un talento preso con un privilegio stanno nel talento.
    if (v.choices.any((f) => f.kind == ChoiceKind.feat && f.id != c.id && c.id.startsWith('${f.id}_'))) continue;
    final key = slot.substring(slot.indexOf('.') + 1);
    for (final x in d.picks(c.id)) {
      if (c.kind == ChoiceKind.feat && v.catalog.entry(x, 'feat') != null) {
        feats.add(feat(x, '${c.id}_'));
      } else {
        choices[key] = [...?choices[key], x];
      }
    }
  }
  for (final (slot, prefix) in [('lesson', 'lesson.'), ('feat', 'feat.')]) {
    if (v.choice(slot) == null) continue;
    for (final x in d.picks(slot)) {
      final max = slot == 'feat' ? v.increase?.max : null;
      feats.add(feat(x, prefix, more: {if (max != null && max != backgroundIncreaseMax) abilityMaxKey: ['$max']}));
    }
  }
  final data = v.classData;
  // Aumenti fissi del 20º livello (Campione primordiale, Corpo e mente): si salvano nella classe.
  for (final f in data == null ? const <ClassFeature>[] : classFeaturesAt(data, v.level)) {
    final bonus = featureBonuses[f.code];
    if (bonus == null || bonus.abilities.isEmpty) continue;
    choices[classIncreaseKey] = [for (final e in bonus.abilities.entries) ...List.filled(e.value, e.key.code)];
    choices[classIncreaseMaxKey] = ['${bonus.abilityMax}'];
  }
  final fixed = data == null ? 1 : fixedHitPointsPerLevel(data.hitDie);
  return v.base.copyWith(
    build: _with(
      b,
      classes: _classes(v, choices: {for (final e in choices.entries) if (e.value.isNotEmpty) e.key: e.value}, hp: [
        ...v.pick.hp.take(v.level - 1),
        // Livelli di prima senza valore salvato: quello fisso, che la scheda usava già.
        for (var i = v.pick.hp.length; i < v.level - 1; i++) i == 0 && v.index == 0 ? data?.hitDie ?? fixed : fixed,
        die ?? fixed,
      ]),
      feats: feats,
      spells: SpellPicks(
        cantrips: [...kept.cantrips, ...d.picks('cantrips'), ...d.picks(inSlot('cantrips'))],
        prepared: [...kept.prepared, ...d.picks('prepared'), ...d.picks(inSlot('prepared'))],
        book: [...kept.book, ...d.picks('book'), ...d.picks('bookExtra')],
      ),
    ),
  );
}
