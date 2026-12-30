// Conferma (30/12/2026, creation_save.dart): si salva una volta sola anche con un doppio tocco, la
// bozza si cancella solo quando il server accetta e se rifiuta resta tutto. Senza rete la scheda
// si apre e la bozza aspetta. "Server finto": FakeCharacterRepository.
import 'dart:async';
import 'package:atlaslantern_flutter/features/characters/data/save_issue_store.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_limits.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_save.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../characters/page_harness.dart';
import 'creation_helpers.dart';
import 'ready_drafts.dart';

class _SlowRepository extends FakeCharacterRepository {
  Completer<void>? wait;

  @override
  Future<void> writeNew(String uid, Character c) async {
    await wait?.future;
    return super.writeNew(uid, c);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CreationCatalog catalog;
  late _SlowRepository repo;
  late ProviderContainer box;
  setUpAll(() async => catalog = CreationCatalog((await loadCompendium()).byId.values));

  Future<void> start({String? uid = 'u1', int already = 0}) async {
    SharedPreferences.setMockInitialValues({});
    repo = _SlowRepository();
    for (var i = 0; i < already; i++) {
      repo.seed(Character(id: 'old$i', base: CharacterBase(name: 'Vecchio $i')));
    }
    box = ProviderContainer(overrides: [characterRepositoryProvider.overrideWithValue(repo), currentUidProvider.overrideWithValue(uid)]);
    addTearDown(box.dispose);
    box.listen(characterListProvider, (_, _) {});
    await box.read(creationDraftProvider.notifier).loaded;
    await box.read(creationDraftProvider.notifier).update((_) => readyDraft('CLS007'));
    await pumpEventQueue();
  }

  Future<CreationSaveResult> save() =>
      box.read(creationSaverProvider).save(CreationView(box.read(creationDraftProvider), catalog), lang: 'it');

  test('doppio tocco: un solo personaggio, poi la bozza sparisce anche dal dispositivo', () async {
    await start();
    final r = await Future.wait([save(), save()]);
    expect(r.map((x) => x.id).toSet(), {'char0'});
    expect(repo.docs, hasLength(1));
    expect(box.read(creationDraftProvider).isEmpty, isTrue);
    expect((await SharedPreferences.getInstance()).getString(creationDraftKey), isNull);
  });

  test('rifiutato: motivo, bozza intera, nessun doppio avviso; riprovando si salva', () async {
    await start();
    repo.failNext = 'permission-denied';
    final r = await save();
    expect((r.id, r.problem, r.code), (null, CreationSaveProblem.denied, 'permission-denied'));
    expect(repo.docs, isEmpty);
    expect(box.read(creationDraftProvider).name, 'Prova');
    expect(box.read(creationDraftProvider).savedId, isNull);
    expect(await box.read(saveIssuesProvider.notifier).loaded(), isEmpty);
    expect((await save()).id, isNotNull);
    expect(repo.docs, hasLength(1));
  });

  test('senza account o con 20 personaggi: niente scritture e bozza intera', () async {
    await start(uid: null);
    expect((await save()).problem, CreationSaveProblem.account);
    await start(already: maxCharacters);
    expect((await save()).problem, CreationSaveProblem.full);
    expect(repo.writes, 0);
    expect(box.read(creationDraftProvider).name, 'Prova');
  });

  test('senza rete: la scheda si apre, la bozza aspetta la risposta e poi sparisce', () async {
    await start();
    repo.wait = Completer();
    final r = await save();
    expect(r.id, 'char0');
    expect(box.read(creationDraftProvider).savedId, 'char0');
    repo.wait!.complete();
    await pumpEventQueue();
    expect(repo.docs, hasLength(1));
    expect(box.read(creationDraftProvider).isEmpty, isTrue);
  });

  test("app chiusa mentre si aspettava: alla riapertura si chiede al server com'è finita", () async {
    await start();
    await box.read(creationDraftProvider.notifier).update((d) => d.withSavedId('perso'));
    await box.read(creationSaverProvider).resume();
    expect(box.read(creationDraftProvider).savedId, isNull, reason: 'mai arrivato: la bozza torna libera');
    expect(box.read(creationDraftProvider).name, 'Prova');
    repo.seed(Character(id: 'gia', base: CharacterBase(name: 'Prova')));
    await box.read(creationDraftProvider.notifier).update((d) => d.withSavedId('gia'));
    await box.read(creationSaverProvider).resume();
    expect(box.read(creationDraftProvider).isEmpty, isTrue);
  });

  test('già arrivato con lo stesso codice: non se ne crea un altro e la bozza si chiude', () async {
    await start();
    repo.seed(Character(id: 'gia', base: CharacterBase(name: 'Prova')));
    await box.read(creationDraftProvider.notifier).update((d) => d.withSavedId('gia'));
    await pumpEventQueue();
    expect((await save()).id, 'gia');
    await pumpEventQueue();
    expect(repo.writes, 0);
    expect(box.read(creationDraftProvider).isEmpty, isTrue);
  });
}
