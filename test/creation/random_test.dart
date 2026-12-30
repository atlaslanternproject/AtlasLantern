// Personaggio casuale (30/12/2026): 2.400 personaggi con semi fissi, su tutte le classi, equilibrati
// e a caso, con le voci SRD e con voci private finte: ognuno supera i controlli dei dieci passi e
// si può salvare. Poi blocchi e "Rigenera il resto". Se fallisce: creation_random.dart.
import 'dart:math';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_missing.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_options.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_random.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_result.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_steps.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CreationCatalog _srd;
late CreationCatalog _member;

void _check(CreationDraft d, CreationCatalog c, String why) {
  expect(d.name, isEmpty, reason: why);
  final v = CreationView(d.withName('Prova'), c);
  expect([for (final m in creationMissing(v)) '${m.choice?.id ?? m.what} ${m.have}/${m.need}'], isEmpty, reason: why);
  expect([for (final p in v.problems) '${p.choice.id} ${p.id}'], isEmpty, reason: why);
  expect(v.done, CreationStep.values.toSet(), reason: why);
  expect(validateCharacter(characterFromDraft(v, id: 'c1', lang: 'it', random: Random(1))), isEmpty, reason: why);
}

void main() {
  setUpAll(() async {
    _srd = CreationCatalog((await loadCompendium()).byId.values);
    _member = CreationCatalog((await loadCompendium(member: true)).byId.values);
  });

  for (final mode in RandomMode.values) {
    test('${mode.name}: 1.200 personaggi, tutti completi', () {
      final classes = <String>{}, species = <String>{}, backgrounds = <String>{};
      for (var seed = 0; seed < 1200; seed++) {
        final c = seed.isEven ? _srd : _member;
        final d = randomDraft(c, Random(seed), mode: mode);
        _check(d, c, '${mode.name}, seme $seed: ${d.classId} ${d.backgroundId} ${d.speciesId}');
        classes.add(d.classId!);
        species.add(d.speciesId!);
        backgrounds.add(d.backgroundId!);
      }
      // Tutte le voci che si possono scegliere escono, comprese quelle private; quella senza dati mai.
      Set<String> usable(String t) => {for (final e in _member.ofType(t)) if (creationUnusable(e).isEmpty) e.id};
      expect(classes, usable('class'));
      expect(classes, isNot(contains('CLS901')));
      expect(species, usable('species'));
      expect(backgrounds, usable('background'));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }

  test('equilibrato: il background alza la primaria, il 15 è sulla primaria', () {
    for (var seed = 0; seed < 200; seed++) {
      final v = CreationView(randomDraft(_srd, Random(seed)), _srd);
      final primary = classPrimary(v.cls!);
      expect(v.draft.bgIncrease.entries.where((e) => e.value == 2).single.key, isIn(primary));
      expect(v.draft.scores.entries.singleWhere((e) => e.value == 15).key, isIn(primary));
    }
  });

  test('rigenera: ciò che è bloccato non cambia, con qualunque blocco', () {
    for (var seed = 0; seed < 300; seed++) {
      final r = Random(seed);
      final before = randomDraft(_member, r, mode: RandomMode.values[seed % 2]);
      var locks = <RandomLock>{};
      for (final l in RandomLock.values) {
        if (r.nextBool()) locks = lockWith(locks, l);
      }
      final after = randomDraft(_member, r, mode: RandomMode.values[seed % 2], keep: before, locks: locks);
      final why = 'seme $seed, $locks';
      _check(after, _member, why);
      final a = CreationView(before, _member), b = CreationView(after, _member);
      if (locks.contains(RandomLock.classe)) expect(after.classId, before.classId, reason: why);
      if (locks.contains(RandomLock.specie)) expect((after.speciesId, after.speciesOption, after.speciesSize), (before.speciesId, before.speciesOption, before.speciesSize), reason: why);
      if (locks.contains(RandomLock.background)) expect((after.backgroundId, after.bgIncrease), (before.backgroundId, before.bgIncrease), reason: why);
      if (locks.contains(RandomLock.punteggi)) expect(b.scores, a.scores, reason: why);
      if (locks.contains(RandomLock.abilita)) expect(b.skills, a.skills, reason: why);
    }
  });

  test('i blocchi seguono le dipendenze', () {
    expect(lockWith({}, RandomLock.punteggi), {RandomLock.punteggi, RandomLock.background});
    expect(lockWith({}, RandomLock.abilita), {RandomLock.abilita, RandomLock.classe, RandomLock.specie, RandomLock.background});
    expect(unlockWith({RandomLock.punteggi, RandomLock.background, RandomLock.specie}, RandomLock.background), {RandomLock.specie});
  });
}
