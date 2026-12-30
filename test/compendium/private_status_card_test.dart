// Card "Contenuti privati su questo dispositivo" (30/12/2026): esito in parole, voci per
// pacchetto, "Controlla ora" che salta il limite di un giorno; 320 px e testo al 200%,
// tema scuro e chiaro. Voci finte. Se fallisce: presentation/group/private_status_card.dart.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/private_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/group/private_status_card.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _pack = utf8.encode(jsonEncode({
  'pack': 'spells', 'source': 'privato', 'version': 2,
  'entries': [
    {'id': 'SPL900', 'slug': 'spell.prova', 'type': 'spell', 'source': 'privato', 'status': 'approvata', 'version': 1,
     'name': {'it': 'Prova', 'en': 'Test'},
     'data': {'level': 1, 'school': 'evocation', 'classes': ['wizard'], 'castingTime': 'action',
       'range': {'kind': 'self'}, 'components': ['v'], 'duration': 'Instantaneous', 'concentration': false, 'ritual': false}},
  ],
}));

class _Source implements PrivateSource {
  int checks = 0;
  @override
  Future<bool> isMember(String uid) async {
    checks++;
    return true;
  }

  @override
  Future<List<int>> download(String file) async => file == 'manifest.json'
      ? utf8.encode(jsonEncode({'packs': {'spells': {'file': 'spells_privato.json', 'version': 2, 'sha256': sha256.convert(_pack).toString()}}}))
      : _pack;
}

void main() {
  late AppLocalizations l;
  setUpAll(() async => l = await AppLocalizations.delegate.load(const Locale('it')));

  for (final light in [false, true]) {
    testWidgets('320 px, testo 200%, tema ${light ? 'chiaro' : 'scuro'}: Controlla ora scarica e conta le voci', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(320, 1400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // Controllo già fatto oggi: senza "Controlla ora" si aspetterebbe domani.
      final store = MemoryPackStore()
        ..checks['public'] = DateTime.now()
        ..checks['privato'] = DateTime.now();
      final src = _Source();
      final c = ProviderContainer(overrides: [
        packStoreProvider.overrideWithValue(store),
        preferencesUidProvider.overrideWithValue('u1'),
        privateSourceProvider.overrideWithValue(src),
        // Solo i pacchetti salvati sul dispositivo (niente asset): si ricarica dopo il controllo.
        compendiumProvider.overrideWith((ref) => CompendiumRepository(loadAsset: (_) async => '', store: store).load()),
      ]);
      addTearDown(c.dispose);
      await t.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildAppTheme(light: light),
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: child!),
          home: const Scaffold(body: SingleChildScrollView(child: PrivateStatusCard())),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.text(l.privateStatusNoPacks), findsOneWidget);
      expect(src.checks, 0, reason: 'controllo già fatto oggi');
      final button = find.byKey(const Key('private-check-now'));
      expect(t.getSize(button).height, greaterThanOrEqualTo(48));
      await t.ensureVisible(button);
      await t.tap(button);
      for (var i = 0; i < 100 && src.checks == 0; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump();
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pumpAndSettle();
      expect(src.checks, 1);
      expect(find.text(l.privateOutcome('success', 1)), findsOneWidget);
      expect(find.text(l.privateStatusPack(l.compTypeName('spell'), 1)), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
