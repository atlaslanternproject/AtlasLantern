// CREAZIONE — il PERSONAGGIO CASUALE (disegni "casuale-regole" e "casuale", 30/12/2026).
// La sorte sceglie solo fra ciò che i dieci passi permettono (creation_view.dart): il risultato
// supera sempre gli stessi controlli. Sempre 1° livello; nome, aspetto e storia restano vuoti,
// li scrive il giocatore.
// - EQUILIBRATO: background che alza una caratteristica primaria della classe, punteggi della
//   tabella "Standard Array by Class" (REG145, SRD 5.2.1 p. 21), +2 alla primaria,
//   incantesimi consigliati dall'SRD (data.recommended), primo pacchetto di equipaggiamento.
// - TUTTO A CASO: qualunque combinazione permessa.
// - BLOCCARE: ciò che è bloccato resta uguale. Punteggi e Abilità dipendono dalle origini, quindi
//   bloccarli blocca anche quelle ([lockWith], [unlockWith]).
// Se una classe esce sempre con la stessa cosa: [_fill]. Solo Dart puro.
import 'dart:math';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';
import 'creation_draft.dart';
import 'creation_equipment.dart';
import 'creation_options.dart';
import 'creation_spells.dart';
import 'creation_view.dart';

enum RandomMode { balanced, wild }

/// Le righe che si possono bloccare.
enum RandomLock { classe, specie, background, punteggi, abilita }

/// Da che cosa dipende ogni riga: i punteggi finali dal background, le abilità dalle tre origini.
const Map<RandomLock, Set<RandomLock>> _needs = {
  RandomLock.punteggi: {RandomLock.background},
  RandomLock.abilita: {RandomLock.classe, RandomLock.specie, RandomLock.background},
};

Set<RandomLock> lockWith(Set<RandomLock> locks, RandomLock l) => {...locks, l, ...?_needs[l]};
Set<RandomLock> unlockWith(Set<RandomLock> locks, RandomLock l) =>
    {for (final x in locks) if (x != l && !(_needs[x]?.contains(l) ?? false)) x};

/// Le scelte che danno abilità (riga "Abilità").
bool _isSkillChoice(CreationChoice c) => c.kind == ChoiceKind.skill || c.kind == ChoiceKind.expertise || c.kind == ChoiceKind.skillOrTool;

CreationDraft randomDraft(CreationCatalog c, Random random, {RandomMode mode = RandomMode.balanced, CreationDraft keep = const CreationDraft(), Set<RandomLock> locks = const {}}) {
  final balanced = mode == RandomMode.balanced;
  T pick<T>(List<T> l) => l[random.nextInt(l.length)];
  List<CompendiumEntry> usable(String type) => [for (final e in c.ofType(type)) if (creationUnusable(e).isEmpty) e];
  // Preferite [good] se ce ne sono, altrimenti tutte: una scelta bloccata non ferma mai la sorte.
  List<T> prefer<T>(List<T> all, bool Function(T) good) => [for (final x in all) if (good(x)) x].isEmpty ? all : [for (final x in all) if (good(x)) x];
  bool raises(CompendiumEntry bg, CompendiumEntry cls) => backgroundAbilityCodes(bg).any(classPrimary(cls).contains);

  final lockedBg = locks.contains(RandomLock.background) ? c.entry(keep.backgroundId, 'background') : null;
  final lockedScores = locks.contains(RandomLock.punteggi) && standardScoresDone(keep.scores) ? keep.scores : null;
  final top = lockedScores?.entries.reduce((a, b) => b.value > a.value ? b : a).key;

  final CompendiumEntry cls = (locks.contains(RandomLock.classe) ? c.entry(keep.classId, 'class') : null) ??
      pick(balanced
          ? prefer(usable('class'), (e) => (lockedBg == null || raises(lockedBg, e)) && (top == null || classPrimary(e).contains(top)))
          : usable('class'));
  final CompendiumEntry bg = lockedBg ?? pick(balanced ? prefer(usable('background'), (e) => raises(e, cls)) : usable('background'));
  final keepSpecies = locks.contains(RandomLock.specie) && c.entry(keep.speciesId, 'species') != null;

  final scores = lockedScores ?? _scores(cls, balanced, random);
  final increase = lockedBg != null && backgroundIncreaseValid(bg, keep.bgIncrease) ? keep.bgIncrease : _increase(bg, cls, scores, balanced, random);

  var d = const CreationDraft().withClass(cls.id).withBackground(bg.id).withSpecies(keepSpecies ? keep.speciesId : pick(usable('species')).id);
  d = d.withScores(scores).withIncrease(increase);
  if (keepSpecies) {
    d = d.copy(speciesSize: keep.speciesSize, speciesOption: keep.speciesOption, speciesSpellAbility: keep.speciesSpellAbility)
        .withPicks('species.feat', keep.picks('species.feat'));
  }
  if (lockedBg != null) d = d.copy(bgTool: keep.bgTool);
  if (locks.contains(RandomLock.abilita)) {
    // Prima le opzioni che danno altre scelte, poi le abilità di prima.
    for (final ch in CreationView(keep, c).choices) {
      if (_isSkillChoice(ch) || ch.kind == ChoiceKind.option && ch.source == GrantSource.privilegio) d = d.withPicks(ch.id, keep.picks(ch.id));
    }
  }
  d = _equipment(d, c, cls, bg, balanced, random);
  return _fill(d, c, balanced, random);
}

/// Serie standard: equilibrata secondo REG145, altrimenti a caso.
Map<String, int> _scores(CompendiumEntry cls, bool balanced, Random random) {
  final table = {for (final e in ((cls.data['standardArray'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()};
  if (balanced) return suggestedStandardArray(table, classPrimary(cls));
  final order = [for (final a in Ast.values) a.code]..shuffle(random);
  return {for (final (i, a) in order.indexed) a: standardArray[i]};
}

/// Aumenti del background: +2/+1 (equilibrato: alla primaria e poi alla più alta), o a caso anche +1/+1/+1.
Map<String, int> _increase(CompendiumEntry bg, CompendiumEntry cls, Map<String, int> scores, bool balanced, Random random) {
  final all = [...backgroundAbilityCodes(bg)]..shuffle(random);
  if (balanced) {
    final primary = classPrimary(cls);
    int rank(String a) => (primary.contains(a) ? 100 : 0) + scores[a]!;
    all.sort((a, b) => rank(b).compareTo(rank(a)));
  }
  final spread = {for (final a in all) a: 1};
  final two = all.length < 2 ? spread : {all[0]: 2, all[1]: 1};
  return (!balanced && random.nextBool() && backgroundIncreaseValid(bg, spread)) || !backgroundIncreaseValid(bg, two) ? spread : two;
}

CreationDraft _equipment(CreationDraft d, CreationCatalog c, CompendiumEntry cls, CompendiumEntry bg, bool balanced, Random random) {
  String option(List<String> l) => balanced ? l.first : l[random.nextInt(l.length)];
  List<String> picks(List<List<String>> from) => [for (final f in from) f.isEmpty ? '' : f[random.nextInt(f.length)]];
  final a = option(classEquipmentOptions(cls.data)), b = option(backgroundEquipmentOptions(bg));
  return d.withClassEquipment(a, picks(classEquipmentChoices(cls.data, a, c.tools))).withBgEquipment(b, picks(backgroundEquipmentChoices(bg, b)));
}

/// Riempie le scelte una alla volta, dalla prima: ognuna può farne comparire altre. La Maestria
/// viene dopo le abilità, gli incantesimi consigliati della classe hanno la precedenza.
CreationDraft _fill(CreationDraft start, CreationCatalog c, bool balanced, Random random) {
  var d = start;
  for (var turn = 0; turn < 200; turn++) {
    final v = CreationView(d, c);
    // Un doppione nato da ciò che è bloccato (es. l'abilità della specie): si rifà.
    final wrong = v.problems.firstOrNull;
    if (wrong != null) {
      d = d.withPicks(wrong.choice.id, [for (final x in d.picks(wrong.choice.id)) if (x != wrong.id) x]);
      continue;
    }
    final open = [for (final x in v.choices) if (d.picks(x.id).length < v.needed(x)) x];
    if (open.isEmpty) return d;
    final ch = open.where((x) => x.kind != ChoiceKind.expertise).firstOrNull ?? open.first;
    final have = d.picks(ch.id);
    final free = [for (final x in v.freeOf(ch)) if (!have.contains(x)) x]..shuffle(random);
    if (balanced) _sortBalanced(free, ch, v);
    d = d.withPicks(ch.id, [...have, free.first]);
  }
  return d;
}

void _sortBalanced(List<String> free, CreationChoice ch, CreationView v) {
  final cls = v.classData;
  final caster = (v.cls?.data['spellcasting'] as Map?)?['ability'];
  final advised = {for (final l in cls?.recommended.values ?? const <List<String>>[]) ...l};
  final owned = {for (final l in classEquipmentLines(v.draft, v.cls!, v.catalog) ?? const <EquipmentLine>[]) l.id};
  final now = recommendedSpells(cls, ch.id, ch.from);
  int rank(String x) => switch (ch.kind) {
        // Consigliati della classe prima; negli altri elenchi (talenti) si lasciano liberi.
        ChoiceKind.cantrip || ChoiceKind.spell => now.contains(x) ? 0 : (ch.source != GrantSource.classe && advised.contains(x) ? 2 : 1),
        ChoiceKind.ability => x == caster ? 0 : 1,
        // Padronanza e Maestria: le armi che si portano davvero.
        ChoiceKind.weapon || ChoiceKind.tool => owned.contains(x) ? 0 : 1,
        _ => 1,
      };
  // Ordinamento stabile: a pari merito resta l'ordine tirato a sorte.
  final order = {for (final (i, x) in free.indexed) x: i};
  free.sort((a, b) => rank(a) != rank(b) ? rank(a).compareTo(rank(b)) : order[a]!.compareTo(order[b]!));
}
