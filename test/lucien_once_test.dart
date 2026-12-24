// Guida di Lucien SOLO al primo accesso di un account (24/12/2026, decisione del
// proprietario). Prove: account ancora in caricamento = nessuna guida; primo accesso =
// guida; "Salta" = vista per sempre, anche dopo riapertura, uscita e nuovo accesso
// (wipeDeviceData tiene mascot.v1), ricarica e aggiornamento; "Ripristina i suggerimenti"
// non la fa tornare; un altro account la vede una volta.
// Se fallisce: mascot_provider.dart (mascotAccountProvider), lucien_guide_gate.dart,
// core/storage/device_wipe.dart (keepOnWipe).
import 'package:atlaslantern_flutter/core/changelog/whats_new.dart';
import 'package:atlaslantern_flutter/core/storage/device_wipe.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide_gate.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/features/settings/data/local_settings_storage.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Account finto che il test cambia: null = in caricamento.
class _Account extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? v) => state = v;
}

final _account = NotifierProvider<_Account, String?>(_Account.new);

/// Apre l'app come all'avvio vero: le scelte di Lucien si rileggono dal dispositivo.
Future<ProviderContainer> _open(WidgetTester t, {String? account, String version = '0.89.0'}) async {
  final saved = await t.runAsync(() => loadSavedMascot(LocalSettingsStorage()));
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(ProviderScope(
    overrides: [
      mascotAccountProvider.overrideWith((ref) => ref.watch(_account)),
      initialMascotProvider.overrideWithValue(saved!),
      currentVersionProvider.overrideWith((ref) async => version),
    ],
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: w!),
      home: const Scaffold(body: LucienGuideGate(child: Text('casa'))),
    ),
  ));
  await t.pumpAndSettle();
  final c = ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
  if (account != null) {
    c.read(_account.notifier).set(account);
    await t.pumpAndSettle();
  }
  return c;
}

Future<void> _skip(WidgetTester t) async {
  await t.tap(find.byKey(const Key('guide-skip')));
  await t.pumpAndSettle();
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('account in caricamento: nessuna guida; poi primo accesso: guida', (t) async {
    final c = await _open(t);
    expect(find.byType(LucienGuide), findsNothing, reason: 'non si decide finché l\'account non è caricato');
    c.read(_account.notifier).set('uid-a');
    await t.pumpAndSettle();
    expect(find.byType(LucienGuide), findsOneWidget);
  });

  testWidgets('già vista: anche durante il caricamento non lampeggia', (t) async {
    final c = await _open(t, account: 'uid-a');
    await _skip(t);
    expect(c.read(mascotProvider).guideSeen('uid-a'), isTrue);
    expect(c.read(mascotProvider).guideSeen('local'), isFalse, reason: 'il visto va all\'account vero');
    final c2 = await _open(t); // riapertura: account ancora null
    expect(find.byType(LucienGuide), findsNothing);
    c2.read(_account.notifier).set('uid-a');
    await t.pumpAndSettle();
    expect(find.byType(LucienGuide), findsNothing);
  });

  testWidgets('"Salta", poi uscita, nuovo accesso, ricarica e aggiornamento: non torna', (t) async {
    await _open(t, account: 'uid-a');
    await _skip(t);
    await t.runAsync(wipeDeviceData); // uscita dall'account
    expect((await t.runAsync(SharedPreferences.getInstance))!.getString(mascotStorageKey), isNotNull);
    await _open(t, account: 'uid-a'); // nuovo accesso (o ricarica del sito)
    expect(find.byType(LucienGuide), findsNothing);
    await _open(t, account: 'uid-a', version: '0.90.0'); // aggiornamento di versione
    expect(find.byType(LucienGuide), findsNothing);
  });

  testWidgets('"Ripristina i suggerimenti" non fa tornare la guida; un altro account la vede', (t) async {
    final c = await _open(t, account: 'uid-a');
    await _skip(t);
    await t.runAsync(() => c.read(mascotProvider.notifier).resetTips());
    await _open(t, account: 'uid-a');
    expect(find.byType(LucienGuide), findsNothing);
    await _open(t, account: 'uid-b');
    expect(find.byType(LucienGuide), findsOneWidget);
  });
}
