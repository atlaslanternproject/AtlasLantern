// CREAZIONE — dall'inizio alla fine (30/12/2026): bozza → Conferma → rilettura dal server finto →
// stessi dati, per le 12 classi e per i casi delicati (doppioni, Maestria, Patto del tomo, Iniziato
// alla magia dell'Umano, Guerriero C, Tiefling Piccolo, tutto privato finto), e l'uscita dalla
// lista del gruppo con la bozza a metà. Poi stile Warlock e interruttore di FeatureFlags.
import 'dart:convert';
import 'dart:math';
import 'package:atlaslantern_flutter/core/config/feature_flags.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_scores.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_save.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_missing.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_prune.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_random.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_steps.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../characters/page_harness.dart';
import 'creation_helpers.dart';
import 'ready_drafts.dart';

late CreationCatalog _srd;
late CreationCatalog _member;

/// Il primo personaggio (semi 0, 1, 2…) con le voci fissate che supera [where].
CreationDraft _find(CreationCatalog c, {String? cls, String? bg, String? species, bool Function(CreationDraft d)? where}) {
  for (var seed = 0; seed < 400; seed++) {
    final d = randomDraft(c, Random(seed), mode: RandomMode.wild, keep: CreationDraft(classId: cls, backgroundId: bg, speciesId: species), locks: {
      if (cls != null) RandomLock.classe,
      if (bg != null) RandomLock.background,
      if (species != null) RandomLock.specie,
    });
    if (where == null || where(d)) return d.withName('Prova');
  }
  throw StateError('nessun personaggio così');
}

Future<void> _roundTrip(CreationDraft d, CreationCatalog catalog) async {
  SharedPreferences.setMockInitialValues({});
  final repo = FakeCharacterRepository();
  final box = ProviderContainer(overrides: [characterRepositoryProvider.overrideWithValue(repo), currentUidProvider.overrideWithValue('u1')]);
  addTearDown(box.dispose);
  box.listen(characterListProvider, (_, _) {});
  final drafts = box.read(creationDraftProvider.notifier);
  await drafts.loaded;
  // Passa anche dal salvataggio della bozza sul dispositivo.
  await drafts.update((_) => draftFromJson(jsonDecode(jsonEncode(draftToJson(d))) as Map<String, Object?>));
  await pumpEventQueue();
  final v = CreationView(box.read(creationDraftProvider), catalog);
  expect([for (final m in creationMissing(v)) '${m.choice?.id ?? m.what} ${m.have}/${m.need}'], isEmpty);
  expect(v.done, CreationStep.values.toSet());

  final r = await box.read(creationSaverProvider).save(v, lang: 'it');
  expect(r.problem, isNull);
  final c = decodeCharacter(r.id!, repo.docs[r.id]!);
  final b = c.base.build;
  expect(c.base.name, d.name);
  expect(b.classes.single.id, d.classId);
  expect(b.classes.single.skills.toSet(), d.classSkills.toSet());
  expect(b.background!.id, d.backgroundId);
  expect(b.background!.increase, d.bgIncrease);
  expect(b.species!.id, d.speciesId);
  if (d.speciesSize != null) expect(c.base.size.name, d.speciesSize);
  expect({for (final e in finalAbilities(c.base).entries) e.key.code: e.value}, v.scores);
  expect(jsonEncode(encodeCharacter(c)), jsonEncode(repo.docs[r.id]), reason: 'rilettura uguale');
  expect(box.read(creationDraftProvider).isEmpty, isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    _srd = CreationCatalog((await loadCompendium()).byId.values);
    _member = CreationCatalog((await loadCompendium(member: true)).byId.values);
  });

  for (var i = 1; i <= 12; i++) {
    final cls = 'CLS${'$i'.padLeft(3, '0')}';
    test('$cls: bozza, Conferma, rilettura, stessi dati', () => _roundTrip(readyDraft(cls), _srd));
  }

  test('Mago Sapiente', () => _roundTrip(_find(_srd, cls: 'CLS007', bg: 'BCK013'), _srd));
  test('Ladro Criminale', () => _roundTrip(_find(_srd, cls: 'CLS006', bg: 'BCK005'), _srd));
  test('Warlock con Patto del tomo',
      () => _roundTrip(_find(_srd, cls: 'CLS012', where: (d) => jsonEncode(draftToJson(d)).contains('pactOfTheTome')), _srd));
  test('Umano con Iniziato alla magia',
      () => _roundTrip(_find(_srd, species: 'SPC010', where: (d) => d.picks('species.feat').contains('TLN048')), _srd));
  test('Monaco a caso', () => _roundTrip(_find(_srd, cls: 'CLS008'), _srd));
  test('Guerriero con il pacchetto C', () => _roundTrip(_find(_srd, cls: 'CLS005', where: (d) => d.classEquipment == 'c'), _srd));
  test('Tiefling Piccolo', () {
    final tiefling = _srd.ofType('species').singleWhere((e) => e.displayName('it') == 'Tiefling').id;
    return _roundTrip(_find(_srd, species: tiefling, where: (d) => d.speciesSize == 'small'), _srd);
  });
  test('tutto di voci private finte', () => _roundTrip(_find(_member, cls: 'CLS900', bg: 'BCK900', species: 'SPC900'), _member));

  test('fuori dalla lista del gruppo a metà bozza: niente di privato resta e non si può confermare', () {
    final clean = pruneDraft(_find(_member, cls: 'CLS900', bg: 'BCK900', species: 'SPC010'), _srd);
    expect((clean.classId, clean.backgroundId, clean.speciesId, clean.name), (null, null, 'SPC010', 'Prova'));
    expect(jsonEncode(draftToJson(clean)), isNot(contains('900')));
    expect(CreationView(clean, _srd).done, isNot(contains(CreationStep.riepilogo)));
  });

  test("l'interruttore resta spento finché il proprietario non dà l'ok", () => expect(FeatureFlags.guidedCreationForAll, isFalse));
}
