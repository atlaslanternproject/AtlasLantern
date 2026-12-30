// CREAZIONE e SALI DI LIVELLO — fra che cosa si sceglie con un privilegio di classe o sottoclasse,
// MODULO UNICO per la creazione (1º livello) e per "Sali di livello" (30/12/2026). Legge solo i dati
// (class_choice.dart) e le voci visibili: vale anche per le classi private.
// [level] = livello nella classe; [taken] = opzioni già prese; [expert] = abilità che hanno già la
// Maestria; [book] = libro degli incantesimi (null = la classe non lo ha).
// Regole: REG066, REG130, REG146, REG147; Forma selvatica SRD 5.2.1 p. 42. Solo Dart puro.
import '../../../compendium/domain/monster.dart';
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';

typedef ChoiceFrom = ({ChoiceKind kind, List<String> from});

/// Privilegio del Mago: gli incantesimi scelti stanno nel libro (Maestria e Incantesimi personali).
bool _fromBook(ClassChoice ch, List<String>? book) => ch.pick == 'spell' && book != null;

ChoiceFrom classChoiceOptions(
  ClassChoice ch,
  CreationCatalog c, {
  required int level,
  required List<String> trained,
  required List<String> Function(String category) feats,
  Set<String> skills = const {},
  Set<String> expert = const {},
  Set<String> taken = const {},
  Set<String> cantripKinds = const {},
  int maxSpell = 0,
  List<String>? book,
}) {
  final options = [
    for (final o in ch.options)
      if (optionAllowed(o, level, taken: {...taken}..remove(o.code), cantripKinds: cantripKinds)) o.code,
  ];
  // Un talento della categoria oppure una delle opzioni scritte (es. Guerriero benedetto).
  if (ch.featCategory != null) return (kind: ChoiceKind.feat, from: [...feats(ch.featCategory!), ...options]);
  if (ch.options.isNotEmpty) return (kind: ChoiceKind.option, from: options);
  switch (ch.pick) {
    case 'expertise':
      return (kind: ChoiceKind.expertise, from: [
        for (final s in c.idsOf('skill')) if (skills.contains(s) && !expert.contains(s) && (ch.from.isEmpty || ch.from.contains(s))) s,
      ]);
    case 'skill':
      return (kind: ChoiceKind.skill, from: ch.from.isNotEmpty ? ch.from : c.idsOf('skill'));
    case 'language':
      return (kind: ChoiceKind.language, from: c.idsOf('language'));
    case 'weaponMastery':
      return (kind: ChoiceKind.weapon, from: [
        for (final w in c.ofType('weapon'))
          if (isWeaponProficient(trained, w.data) && (ch.attackKind == null || w.data['attackKind'] == ch.attackKind)) w.id,
      ]);
    case 'beastForm':
      return (kind: ChoiceKind.option, from: [
        for (final m in c.ofType(monsterType))
          if (wildShapeMinLevel(m) case final min? when min <= level) m.id,
      ]);
    case 'spell' when _fromBook(ch, book):
      // Già nel libro e forse già preparati: non sono doppioni, perciò [ChoiceKind.option].
      return (kind: ChoiceKind.option, from: [
        for (final s in book!)
          if (c.byId[s] case final e?)
            if ((ch.spellLevel == null || CreationCatalog.spellLevel(e) == ch.spellLevel) &&
                // Maestria negli incantesimi: solo quelli con tempo di lancio di un'azione (SRD p. 79).
                (ch.feature != 'spellMastery' || e.data['castingTime'] == 'action'))
              s,
      ]);
    case 'spell':
      final lists = [for (final id in ch.from) if (c.byId[id] case final e?) classSpellListCode(e.slug)];
      final levels = ch.spellLevel == null ? [for (var l = 0; l <= maxSpell; l++) l] : [ch.spellLevel!];
      return (kind: ChoiceKind.spell, from: {
        for (final l in levels)
          for (final list in lists.isEmpty ? <String?>[null] : lists) ...c.spells(l, list: list),
      }.toList());
  }
  return (kind: ChoiceKind.option, from: ch.from);
}
