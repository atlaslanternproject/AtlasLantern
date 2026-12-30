// SALI DI LIVELLO — TUTTE le scelte di una salita, dai dati di classe, sottoclasse e talenti
// (30/12/2026): solo ciò che il livello nuovo dà in più, più le sostituzioni aperte. L'ordine è
// quello della pagina. Se una scelta manca o ha il numero sbagliato: è qui (o nei dati).
// Regole: REG023, REG024, REG051, REG052, REG066, REG067, REG069, REG147. Solo Dart puro.
import '../../../creation/domain/class_choice_options.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_choice.dart';
import '../../../creation/domain/creation_choices.dart';
import '../../../creation/domain/creation_feat_choices.dart';
import '../../../creation/domain/creation_steps.dart';
import '../character_scores.dart';
import 'level_up_owned.dart';
import 'level_up_slots.dart';
import 'level_up_view.dart';

const CreationStep _step = CreationStep.classe;

/// Invocatore sapiente (SRD 5.2.1 p. 82): incantesimi in più nel libro, della scuola indicata.
const Map<String, String> _bookSchools = {'evocationSavant': 'evocation'};

/// Suppliche che si legano a un trucchetto da warlock con danni (true = con tiro per colpire).
const Map<String, bool> _cantripOptions = {'agonizingBlast': false, 'eldritchSpear': false, 'repellingBlast': true};

/// Supplica che dà un talento di origini (SRD 5.2.1 p. 72).
const String _lessons = 'lessonsOfTheFirstOnes';

CreationChoice _choice(String id, ChoiceKind kind, int count, List<String> from,
        {GrantSource source = GrantSource.classe, Map<String, String> title = const {}, Map<String, Map<String, String>> names = const {}}) =>
    CreationChoice(id: id, step: _step, source: source, kind: kind, count: count, from: from, title: title, optionNames: names);

List<CreationChoice> levelUpChoices(LevelUpView v, {required Set<String> trained, required Set<String> expert}) {
  final cls = v.classData, e = v.cls;
  if (cls == null || e == null) return const [];
  final c = v.catalog, d = v.draft, sub = v.subclassData;
  final out = <CreationChoice>[
    if (v.pick.subclass == null && v.level >= cls.subclassLevel)
      _choice('subclass', ChoiceKind.option, 1, [for (final s in c.ofType('subclass')) if (s.data['class'] == e.id && SubclassData.fromData(s.data) != null) s.id]),
  ];
  final max = highestSpellLevel(cls, v.level);
  final newBook = [...v.base.build.spells.book, ...d.picks('book'), ...d.picks('bookExtra')];
  final book = cls.spellcasting?.spellbook == null ? null : newBook;
  final weapons = [...cls.weapons, for (final g in v.grantsOfClass) ...g.weapons];
  final features = {
    if (cls.spellcasting != null) 'spellcasting',
    for (final ch in [...cls.choices, ...?sub?.choices]) if (ch.level <= v.level && ch.featCategory != null) ch.featCategory!,
  };
  List<String> feats(String? category, {Set<String> more = const {}}) =>
      featsOf(c, category, level: v.characterLevel, scores: finalAbilities(v.base), features: {...features, ...more});
  final cantrips = [for (final x in v.base.build.spells.cantrips) if (!v.left('cantrips').contains(x)) x, ...d.picks('cantrips'), ...d.picks(inSlot('cantrips'))];

  void featured(String prefix, ClassChoice ch, int count, String id) {
    final key = classChoiceKey(ch), slot = '$prefix.$key';
    final picks = d.picks(id);
    // Tutto ciò che si avrà di questa scelta, oltre a ciò che si sta scegliendo qui.
    final owned = [
      for (final x in v.pick.choices[key] ?? const <String>[]) if (!v.left(slot).contains(x)) x,
      for (final other in [slot, inSlot(slot)]) if (other != id) ...d.picks(other),
    ];
    final (:kind, :from) = classChoiceOptions(ch, c,
        level: v.level, trained: weapons, skills: trained, expert: expert, taken: {...owned, ...picks}, maxSpell: max, book: book,
        cantripKinds: ownedCantripKinds(c, cantrips), feats: (cat) => feats(cat, more: {cat}));
    final again = {for (final o in ch.options) if (o.repeatable) o.code};
    final free = [for (final x in from) if ((!owned.contains(x) || again.contains(x)) && !v.left(slot).contains(x)) x];
    final title = [...cls.features, ...?sub?.features].where((f) => f.code == ch.feature).firstOrNull?.name ?? const <String, String>{};
    out.add(_choice(id, kind, count, free, source: GrantSource.privilegio, title: title, names: {for (final o in ch.options) o.code: o.name}));
    if (kind == ChoiceKind.feat) {
      for (final f in picks) {
        if (c.entry(f, 'feat') case final feat?) out.addAll(featChoices(feat, '${id}_', _step, d, c));
      }
    }
    for (final o in ch.options.where((o) => picks.contains(o.code))) {
      String sub(String pick, [int? level]) => '$prefix.${choiceKey(o.code, ch.level, pick: pick, spellLevel: level)}';
      for (final p in o.grants.picks) {
        out.add(_choice(p.level == 0 ? sub('cantrip') : sub('spell', p.level), p.level == 0 ? ChoiceKind.cantrip : ChoiceKind.spell, p.count,
            c.spells(p.level, list: p.list, ritual: p.ritual), source: GrantSource.privilegio, title: o.name));
      }
      if (_cantripOptions[o.code] case final attack?) {
        final had = v.pick.choices[choiceKey(o.code, ch.level, pick: 'cantrip')] ?? const <String>[];
        out.add(_choice(sub('cantrip'), ChoiceKind.option, 1, [
          for (final x in damageCantrips(c, cantrips, attack: attack)) if (!had.contains(x)) x,
        ], source: GrantSource.privilegio, title: o.name));
      }
      if (o.code == _lessons) {
        out.add(_choice('lesson', ChoiceKind.feat, 1, feats('origin'), source: GrantSource.privilegio, title: o.name));
        if (c.entry(d.picks('lesson').firstOrNull, 'feat') case final feat?) out.addAll(featChoices(feat, 'lesson.', _step, d, c));
      }
    }
  }

  final newSub = v.pick.subclass == null;
  for (final (prefix, choices, isNew) in [('class', cls.choices, false), ('sub', sub?.choices ?? const <ClassChoice>[], newSub)]) {
    for (final ch in choices.where((ch) => ch.stored)) {
      final n = choiceCountAt(cls, ch, v.level) - (isNew ? 0 : choiceCountAt(cls, ch, v.level - 1));
      if (n > 0) featured(prefix, ch, n, '$prefix.${classChoiceKey(ch)}');
    }
  }
  if (sub != null && newSub && sub.spellOptions.isNotEmpty) {
    out.add(_choice('sub.${choiceKey('spellOptions', cls.subclassLevel)}', ChoiceKind.option, 1, [for (final o in sub.spellOptions) o.code],
        source: GrantSource.privilegio, title: sub.features.firstOrNull?.name ?? const {}, names: {for (final o in sub.spellOptions) o.code: o.name}));
  }

  // Aumento dei punteggi o talento (REG023); al 19 anche i doni epici.
  final gained = classFeaturesAt(cls, v.level).where((f) => f.code == asiFeature || f.code == epicBoonFeature).firstOrNull;
  if (gained != null) {
    out.add(_choice('feat', ChoiceKind.feat, 1, feats(null), source: GrantSource.privilegio, title: gained.name));
    if (c.entry(d.picks('feat').firstOrNull, 'feat') case final feat?) {
      if (AbilityIncrease.fromData(feat.data['abilityIncrease']) case final inc?) {
        out.add(_choice('feat.abilities', ChoiceKind.ability, inc.options.first.fold(0, (a, b) => a + b), [for (final a in inc.abilities) a.code],
            source: GrantSource.talento, title: feat.name));
      }
      out.addAll(featChoices(feat, 'feat.', _step, d, c));
    }
  }

  out.addAll(_spells(v, cls, max, book));
  for (final s in levelSwaps(v.base, v.pick, cls, v.oldSubclassData, c)) {
    if (v.left(s.slot).isEmpty) continue;
    if (s.choice case final ch?) {
      featured(s.slot.split('.').first, ch, 1, inSlot(s.slot));
    } else {
      final had = s.slot == 'cantrips' ? v.base.build.spells.cantrips : v.base.build.spells.prepared;
      out.add(_choice(inSlot(s.slot), s.slot == 'cantrips' ? ChoiceKind.cantrip : ChoiceKind.spell, 1, [
        for (final x in v.classSpells(s.slot == 'cantrips' ? 0 : null)) if (!had.contains(x) && !d.picks(s.slot).contains(x)) x,
      ]));
    }
  }
  return out;
}

List<CreationChoice> _spells(LevelUpView v, ClassData cls, int max, List<String>? book) {
  if (cls.spellcasting == null) return const [];
  final spells = v.base.build.spells, d = v.draft;
  int more(int Function(ClassData c, int level) f) => f(cls, v.level) - f(cls, v.level - 1);
  final cantrips = more(cantripsKnown), prepared = more(preparedSpells), pages = more(spellbookSpells);
  final all = v.classSpells(null);
  final sub = v.subclassData;
  final school = [for (final f in sub?.features ?? const <ClassFeature>[]) if (f.level <= v.level) ?_bookSchools[f.code]].firstOrNull;
  // Due appena si ha il privilegio, poi uno a ogni nuovo livello di slot.
  final extra = school == null || book == null ? 0 : (v.pick.subclass == null ? 2 : (max > highestSpellLevel(cls, v.level - 1) ? 1 : 0));
  return [
    if (cantrips > 0) _choice('cantrips', ChoiceKind.cantrip, cantrips, [for (final x in v.classSpells(0)) if (!spells.cantrips.contains(x)) x]),
    if (pages > 0)
      _choice('book', ChoiceKind.spell, pages, [for (final x in all) if (!spells.book.contains(x) && !d.picks('bookExtra').contains(x)) x]),
    if (extra > 0)
      _choice('bookExtra', ChoiceKind.spell, extra, [
        for (final x in all)
          if (v.catalog.byId[x]!.data['school'] == school && !spells.book.contains(x) && !d.picks('book').contains(x)) x,
      ], title: sub!.features.firstWhere((f) => _bookSchools.containsKey(f.code)).name),
    if (prepared > 0)
      _choice('prepared', ChoiceKind.spell, prepared, [
        for (final x in book ?? all) if (!spells.prepared.contains(x) && !d.picks(inSlot('prepared')).contains(x)) x,
      ]),
  ];
}
