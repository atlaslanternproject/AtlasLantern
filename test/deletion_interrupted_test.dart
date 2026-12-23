// ELIMINAZIONE INTERROTTA (22/12/2026): se l'eliminazione dell'account si ferma tra il
// profilo e l'account, al rientro la pagina "Crea username" propone di finirla invece di
// chiedere un nome nuovo; "Tengo l'account" torna alla scelta dell'username.
// Se fallisce: lib/features/auth/data/deletion_marker.dart, auth_controller.dart,
// presentation/widgets/interrupted_deletion_card.dart o core/storage/device_wipe.dart.
import 'package:atlaslantern_flutter/core/storage/device_wipe.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/auth/data/deletion_marker.dart';
import 'package:atlaslantern_flutter/features/auth/data/repositories/auth_repository.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/pages/create_username_page.dart';
import 'package:atlaslantern_flutter/features/auth/providers/access_provider.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/auth/providers/deletion_pending_provider.dart';
import 'package:atlaslantern_flutter/features/profile/data/repositories/user_repository.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemMarker extends DeletionMarker {
  _MemMarker([this.value]);
  String? value;
  @override
  Future<void> mark(String uid) async => value = uid;
  @override
  Future<String?> pendingUid() async => value;
  @override
  Future<void> clear() async => value = null;
}

class _User extends Fake implements User {
  _User(this.uid);
  @override
  final String uid;
  @override
  List<UserInfo> get providerData => const [];
}

class _Auth extends Fake implements AuthRepository {
  String? failAt;
  @override
  User? get currentUser => _User('u1');
  Future<void> _step(String name) async {
    if (failAt == name) {
      failAt = null;
      throw StateError('interrotto: $name');
    }
  }

  @override
  Future<void> reauthenticate({String? password}) => _step('accesso');
  @override
  Future<void> deleteCurrentUser() => _step('account');
  @override
  Future<void> signOut() async {}
}

class _Users extends Fake implements UserRepository {
  @override
  Future<void> ensureOnline() async {}
  @override
  Future<void> deleteProfile() async {}
}

Future<void> _pumpPage(WidgetTester t, _MemMarker marker) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = const Size(412, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        userChangesProvider.overrideWith((ref) => Stream.value(_User('u1'))),
        deletionMarkerProvider.overrideWithValue(marker),
      ],
      child: MaterialApp(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CreateUsernamePage(),
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  test('fermata tra profilo e account: il segno resta; finita: il segno sparisce', () async {
    final marker = _MemMarker();
    final auth = _Auth()..failAt = 'account';
    final c = AuthController(auth, _Users(), deletionMarker: marker);
    await expectLater(c.deleteAccount(password: 'x'), throwsStateError);
    expect(marker.value, 'u1');
    await c.deleteAccount(password: 'x'); // nuovo tentativo: va fino in fondo
    expect(marker.value, isNull);
  });

  test('fermata prima del profilo (password sbagliata): nessun segno', () async {
    final marker = _MemMarker();
    final c = AuthController(_Auth()..failAt = 'accesso', _Users(), deletionMarker: marker);
    await expectLater(c.deleteAccount(password: 'x'), throwsStateError);
    expect(marker.value, isNull);
  });

  test("l'uscita (pulizia del dispositivo) non cancella il segno", () async {
    SharedPreferences.setMockInitialValues({deletionPendingKey: 'u1', 'altro': 'x'});
    await wipeDeviceData();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(deletionPendingKey), 'u1');
    expect(prefs.getString('altro'), isNull);
  });

  testWidgets('segno di questo account: si propone di finire, "Tengo l\'account" torna al nome', (t) async {
    final marker = _MemMarker('u1');
    await _pumpPage(t, marker);
    expect(find.byKey(const Key('deletion-interrupted')), findsOneWidget);
    expect(find.byType(TextField), findsNothing); // niente richiesta dell'username
    expect(find.text('Elimina il mio account per sempre'), findsOneWidget); // stesso riquadro delle Impostazioni
    await t.tap(find.byKey(const Key('deletion-interrupted-keep')));
    await t.pump(const Duration(milliseconds: 500));
    expect(marker.value, isNull);
    expect(find.byKey(const Key('deletion-interrupted')), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('segno di un altro account: la pagina chiede l\'username come sempre', (t) async {
    await _pumpPage(t, _MemMarker('altro'));
    expect(find.byKey(const Key('deletion-interrupted')), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });
}
