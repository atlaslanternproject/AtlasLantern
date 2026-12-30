// Ritratto dei personaggi (30/12/2026), con "Storage finto" in memoria: resta sul dispositivo fino a
// Conferma, parte solo dopo il sì del server, un caricamento fallito non perde niente e si riprova,
// "Cambia" e "Togli", elenco e scheda, cancellazione con il personaggio e con l'account.
// Con l'interruttore spento nessuno chiama Storage. Regole del server: test/firestore_rules.
// Se fallisce: characters/data/portrait_outbox.dart, creation/data/creation_save.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/core/config/feature_flags.dart';
import 'package:atlaslantern_flutter/features/characters/data/portrait_outbox.dart';
import 'package:atlaslantern_flutter/features/characters/data/portrait_repository.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/portrait/ornate_portrait.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_actions.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/characters/providers/portrait_providers.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_portrait_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_save.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import '../creation/creation_helpers.dart';
import '../creation/ready_drafts.dart';
import 'page_harness.dart';

class FakePortraits implements PortraitRepository {
  final Map<String, Uint8List> files = {};
  int calls = 0;
  bool fail = false;

  void _call() {
    calls++;
    if (fail) throw TimeoutException('senza rete');
  }

  @override
  Future<Set<String>> list(String uid) async {
    _call();
    return files.keys.toSet();
  }

  @override
  Future<String> url(String uid, String id) async => 'https://prova.test/$id';

  @override
  Future<void> upload(String uid, String id, Uint8List jpeg) async {
    _call();
    files[id] = jpeg;
  }

  @override
  Future<void> delete(String uid, String id) async {
    _call();
    files.remove(id);
  }

  @override
  Future<void> deleteAll(String uid) async => files.clear();
}

class _SlowRepository extends FakeCharacterRepository {
  Completer<void>? wait;

  @override
  Future<void> writeNew(String uid, Character c) async {
    await wait?.future;
    return super.writeNew(uid, c);
  }
}

Uint8List picture(int r) => img.encodeJpg(img.fill(img.Image(width: 82, height: 130), color: img.ColorRgb8(r, 80, 120)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CreationCatalog catalog;
  late FakePortraits storage;
  late _SlowRepository repo;
  late ProviderContainer box;
  final red = picture(200), blue = picture(10);
  setUpAll(() async => catalog = CreationCatalog((await loadCompendium()).byId.values));
  setUp(() {
    storage = FakePortraits();
    repo = _SlowRepository();
  });

  overrides({bool on = true}) => [
        portraitRepositoryProvider.overrideWithValue(storage),
        portraitsEnabledProvider.overrideWithValue(on),
        portraitPickerProvider.overrideWithValue((_) async => red),
      ];

  Future<void> start({bool on = true, Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues(prefs);
    box = ProviderContainer(overrides: [
      characterRepositoryProvider.overrideWithValue(repo),
      currentUidProvider.overrideWithValue('u1'),
      ...overrides(on: on),
    ]);
    addTearDown(box.dispose);
    box.listen(characterListProvider, (_, _) {});
    await box.read(creationDraftProvider.notifier).loaded;
    await box.read(creationDraftProvider.notifier).update((_) => readyDraft('CLS007'));
    await box.read(portraitOutboxProvider.notifier).loaded;
    await pumpEventQueue();
  }

  Future<CreationSaveResult> save() =>
      box.read(creationSaverProvider).save(CreationView(box.read(creationDraftProvider), catalog), lang: 'it');
  Future<void> choose(Uint8List jpeg) => box.read(creationPortraitProvider.notifier).set(jpeg);
  Future<Object?> stored(String key) async => (await SharedPreferences.getInstance()).get(key);

  test('interruttore acceso (30/12/2026: ok del proprietario e regole Storage pubblicate)', () {
    expect(FeatureFlags.characterPortraitsEnabled, isTrue);
  });

  test('prima di Conferma resta sul dispositivo; dopo il sì del server parte e la copia sparisce', () async {
    await start();
    await choose(red);
    expect(await stored(creationPortraitKey), isNotNull);
    expect(storage.calls, 0);
    repo.wait = Completer();
    final saving = save();
    await pumpEventQueue();
    expect(storage.calls, 0, reason: 'il server non ha ancora risposto');
    repo.wait!.complete();
    final id = (await saving).id!;
    await pumpEventQueue();
    expect(storage.files, {id: red});
    expect(box.read(creationPortraitProvider), isNull);
    expect((await stored(creationPortraitKey), await stored(portraitOutboxKey)), (null, null));
  });

  test('personaggio rifiutato: niente caricamento e il ritratto resta nella bozza', () async {
    await start();
    await choose(red);
    repo.failNext = 'permission-denied';
    expect((await save()).id, isNull);
    await pumpEventQueue();
    expect(storage.files, isEmpty);
    expect(box.read(creationPortraitProvider), red);
    expect(box.read(portraitOutboxProvider).items, isEmpty);
    final id = (await save()).id!;
    await pumpEventQueue();
    expect(storage.files.keys, [id]);
  });

  test('caricamento fallito: personaggio salvo, avviso, Riprova; anche dopo aver chiuso l\'app', () async {
    await start();
    await choose(red);
    storage.fail = true;
    final id = (await save()).id!;
    await pumpEventQueue();
    expect(repo.docs.keys, [id]);
    expect(box.read(portraitOutboxProvider).failed, {id});
    expect(await hasPendingPortraits(), isTrue);
    final left = await stored(portraitOutboxKey);
    // Riprova.
    storage.fail = false;
    await box.read(portraitOutboxProvider.notifier).retry();
    expect(storage.files, {id: red});
    expect(box.read(portraitOutboxProvider).items, isEmpty);
    expect(await hasPendingPortraits(), isFalse);
    // App riaperta con l'immagine ancora in attesa: riparte da sola.
    storage.files.clear();
    await start(prefs: {portraitOutboxKey: left!});
    await pumpEventQueue();
    expect(storage.files, {id: red});
  });

  test('Cambia, Togli ed eliminazione del personaggio; un personaggio che non c\'è più non lascia file', () async {
    await start();
    repo.seed(Character(id: 'p1', base: const CharacterBase(name: 'Prova')));
    final outbox = box.read(portraitOutboxProvider.notifier);
    await outbox.put('p1', red);
    await outbox.put('p1', blue);
    expect(storage.files, {'p1': blue});
    await outbox.put('p1', null);
    expect(storage.files, isEmpty);
    await outbox.put('p1', red);
    box.read(characterActionsProvider).delete('p1');
    await pumpEventQueue();
    expect(repo.docs, isEmpty);
    expect(storage.files, isEmpty);
    await outbox.put('sparito', red);
    expect(storage.files, isEmpty);
    storage.files.addAll({'a': red, 'b': blue});
    await box.read(deleteMyPortraitsProvider)();
    expect(storage.files, isEmpty);
  });

  test('due cambi di fila mentre il primo è in viaggio: online resta l\'ultimo', () async {
    await start();
    repo.seed(Character(id: 'p1', base: const CharacterBase(name: 'Prova')));
    final outbox = box.read(portraitOutboxProvider.notifier);
    await Future.wait([outbox.put('p1', red), outbox.put('p1', blue)]);
    await outbox.flush();
    expect(storage.files, {'p1': blue});
    expect(box.read(portraitOutboxProvider).items, isEmpty);
  });

  test('interruttore spento: nessuna chiamata a Storage', () async {
    await start(on: false);
    await box.read(portraitListProvider.future);
    expect(box.read(characterPortraitProvider('p1')), isNull);
    await save();
    box.read(characterActionsProvider).delete('char0');
    await box.read(deleteMyPortraitsProvider)();
    await pumpEventQueue();
    expect(storage.calls, 0);
  });

  for (final (width, text, light) in [(320.0, 2.0, false), (390.0, 1.0, true), (1280.0, 1.0, false)]) {
    testWidgets('Aspetto e Riepilogo ${width.toInt()} px, testo ${(text * 100).toInt()}%: carica, cambia, togli', (t) async {
      final data = (await t.runAsync(loadCompendium))!;
      Future<void> open(int step, {Uint8List? portrait}) => pumpCreation(t, data, size: Size(width, 3200), text: text, light: light, overrides: [
            characterRepositoryProvider.overrideWithValue(repo),
            currentUidProvider.overrideWithValue('u1'),
            ...overrides(),
          ], prefs: {
            creationDraftKey: jsonEncode(draftToJson(readyDraft('CLS007').withStep(step))),
            if (portrait != null) creationPortraitKey: base64Encode(portrait),
          });
      await open(7);
      expect(find.text('Carica un ritratto'), findsOneWidget);
      expect(find.byKey(const Key('portrait-remove')), findsNothing);
      expect(t.getSize(find.byKey(const Key('portrait-pick'))).height, greaterThanOrEqualTo(48));
      await t.ensureVisible(find.byKey(const Key('portrait-pick')));
      await t.tap(find.byKey(const Key('portrait-pick')));
      await t.pumpAndSettle();
      expect(find.byType(OrnatePortrait), findsOneWidget);
      expect(find.text('Cambia'), findsOneWidget);
      expect(find.text('Componi lo sprite a pezzi (in arrivo)'), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('portrait-remove')));
      await t.tap(find.byKey(const Key('portrait-remove')));
      await t.pumpAndSettle();
      expect(find.byType(OrnatePortrait), findsNothing);
      await open(9, portrait: red);
      expect(find.byType(RoundPortrait), findsOneWidget);
      expect(t.takeException(), isNull);
      expect(storage.calls, 0);
    });

    testWidgets('elenco e scheda ${width.toInt()} px, testo ${(text * 100).toInt()}%', (t) async {
      repo.seed(Character(id: 'p1', base: const CharacterBase(name: 'Prova')));
      Future<ProviderContainer> open(String where) => pumpCharacterApp(t, repo, initial: where, size: Size(width, 2400), textScale: text,
          theme: light ? ThemeMode.light : ThemeMode.dark, overrides: overrides());
      await open('/');
      expect(find.byType(RoundPortrait), findsNothing, reason: 'senza ritratto resta l\'icona');
      storage.fail = true;
      await open(AppRoutes.character('p1'));
      expect(find.byKey(const Key('portrait-pick')), findsNothing, reason: 'i pulsanti stanno in Modifica');
      Future<void> edit() async {
        await t.tap(find.byKey(const Key('character-menu')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('character-edit')));
        await t.pumpAndSettle();
      }

      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await edit();
      expect(find.text('Carica un ritratto'), findsOneWidget);
      await tap(find.byKey(const Key('portrait-pick')));
      expect(find.byKey(const Key('portrait-failed')), findsNWidgets(2), reason: 'in Modifica e sulla scheda');
      await tap(find.text('Annulla'));
      expect(find.byType(OrnatePortrait), findsOneWidget);
      expect(find.byKey(const Key('portrait-failed')), findsOneWidget);
      storage.fail = false;
      await t.tap(find.byKey(const Key('portrait-retry')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('portrait-failed')), findsNothing);
      expect(storage.files.keys, ['p1']);
      // Togliere chiede conferma.
      await edit();
      await tap(find.byKey(const Key('portrait-remove')));
      await tap(find.text('Annulla').last);
      expect(storage.files.keys, ['p1']);
      await tap(find.byKey(const Key('portrait-remove')));
      await tap(find.text('Togli').last);
      expect(storage.files, isEmpty);
      expect(t.takeException(), isNull);
    });
  }

  test('regole Storage: stesso limite e stessi tipi del ritratto del profilo', () {
    final rules = File('storage.rules').readAsStringSync();
    final block = rules.substring(rules.indexOf('match /users/{uid}/characters/{characterId}'), rules.indexOf('// PACCHETTO PRIVATO'));
    expect(block, contains('request.resource.size < 1024 * 1024'));
    expect(block, contains('image/(jpeg|png|webp)'));
  });
}
