// Test del pacchetto privato e della lista del gruppo (senza Firebase: fonti finte).
// - solo chi è nella lista scarica; impronta sbagliata = scartato; una volta al giorno;
// - chi esce dalla lista perde anche la copia sul dispositivo;
// - la pagina "Lista del gruppo" mostra errori con perché e cosa fare.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/private_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/group/group_list_page.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/auth/data/server_functions.dart';
import 'package:atlaslantern_flutter/features/settings/provider/dev_mode_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pacchetto privato finto (nessun contenuto vero fuori SRD nei test).
String _pack(int version) => jsonEncode({
      'pack': 'spells', 'source': 'privato', 'version': version,
      'entries': [
        {'id': 'SPL900', 'slug': 'spell.prova', 'type': 'spell', 'source': 'privato', 'status': 'approvata',
         'version': 1, 'name': {'it': 'Prova', 'en': 'Test'},
         'data': {'level': 1, 'school': 'evocation', 'classes': ['wizard'], 'castingTime': 'action',
           'range': {'kind': 'self'}, 'components': ['v'], 'duration': 'Instantaneous',
           'concentration': false, 'ritual': false}},
      ],
    });

class _Source implements PrivateSource {
  _Source({this.member = true, this.goodSha = true});
  bool member;
  bool goodSha;
  int downloads = 0;
  final pack = utf8.encode(_pack(2));

  @override
  Future<bool> isMember(String uid) async => member;

  @override
  Future<List<int>> download(String file) async {
    downloads++;
    if (file == 'manifest.json') {
      final sha = goodSha ? sha256.convert(pack).toString() : 'x';
      return utf8.encode(jsonEncode({'packs': {'spells': {'file': 'spells_privato.json', 'version': 2, 'sha256': sha}}}));
    }
    return pack;
  }
}

class _Fns implements ServerFunctions {
  @override
  Future<List<(String, String)>> groupMembers(String action, {String? username, String? uid}) async {
    if (action == 'add') throw FirebaseFunctionsException(message: 'username-not-found', code: 'not-found');
    return [('uid1', 'Mario_99')];
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  final day = DateTime(2026, 12, 8, 9);

  test('membro: scarica, controlla l\'impronta, una volta al giorno dopo un controllo riuscito', () async {
    final store = MemoryPackStore();
    final src = _Source(goodSha: false);
    final sync = PrivatePackSync(store: store, source: src);
    expect((await sync.check('u1', now: day)).outcome, PrivateOutcome.badHash);
    expect(await store.names(), [privateStatusKey]); // impronta sbagliata: scartato
    // 30/12/2026: un controllo non riuscito non blocca per un giorno: si riprova subito.
    src.goodSha = true;
    final ok = await sync.check('u1', now: day.add(const Duration(hours: 3)));
    expect([ok.outcome, ok.packsChanged, ok.entries], [PrivateOutcome.success, true, 1]);
    expect((await sync.check('u1', now: day.add(const Duration(hours: 5)))).skipped, isTrue);
    final data = await CompendiumRepository(loadAsset: (p) => File(p).readAsString(), store: store).load();
    expect(data.byId['SPL900']?.name['it'], 'Prova');
  });

  test('chi esce dalla lista perde anche la copia sul dispositivo', () async {
    final store = MemoryPackStore()..packs['privato.spells'] = _pack(1);
    final src = _Source(member: false);
    final r = await PrivatePackSync(store: store, source: src).check('u1', now: day);
    expect([r.outcome, r.packsChanged], [PrivateOutcome.notMember, true]);
    expect(store.packs.keys, [privateStatusKey]);
    expect(src.downloads, 0);
  });

  testWidgets('Lista del gruppo: elenco e errore con perché e cosa fare', (tester) async {
    final c = ProviderContainer(overrides: [
      preferencesUidProvider.overrideWithValue(null),
      compendiumProvider.overrideWith((ref) async => CompendiumData(const [])),
    ]);
    addTearDown(c.dispose);
    c.read(devModeProvider.notifier).enable();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GroupListPage(functions: _Fns()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Mario_99'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nessuno');
    await tester.tap(find.text('Aggiungi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Questo username non esiste'), findsOneWidget);
    expect(find.textContaining('functions/not-found'), findsOneWidget);
  });
}
