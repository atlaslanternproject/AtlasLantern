// F5.2 — caso 1, ELIMINA ACCOUNT: conferma dell'accesso, personaggi, profilo, account per
// ultimo; senza rete non si parte; se si interrompe si rientra e si riprova.
// Se fallisce: lib/features/auth/domain/account_deletion.dart o auth_controller.dart.
import 'package:atlaslantern_flutter/features/auth/data/repositories/auth_repository.dart';
import 'package:atlaslantern_flutter/features/auth/domain/account_deletion.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/profile/data/repositories/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Un "server finto": cosa esiste ancora, e un passo che si può far fallire una volta.
class _World {
  bool online = true;
  bool characters = true;
  bool profile = true;
  bool account = true;
  bool signedIn = true;
  String? failOnceAt;
  final log = <String>[];

  Future<void> step(String name, void Function() effect) async {
    log.add(name);
    if (failOnceAt == name) {
      failOnceAt = null;
      throw StateError('interrotto: $name');
    }
    effect();
  }
}

class _Auth extends Fake implements AuthRepository {
  _Auth(this.w);
  final _World w;
  @override
  Future<void> reauthenticate({String? password}) => w.step('accesso', () {});
  @override
  Future<void> deleteCurrentUser() => w.step('account', () => w.account = false);
  @override
  Future<void> signOut() => w.step('uscita', () => w.signedIn = false);
}

class _Users extends Fake implements UserRepository {
  _Users(this.w);
  final _World w;
  @override
  Future<void> ensureOnline() async {
    w.log.add('rete');
    if (!w.online) throw const AccountOfflineException();
  }

  @override
  Future<void> deleteProfile() => w.step('profilo', () => w.profile = false); // ripetibile
}

Future<void> _delete(_World w) => AuthController(_Auth(w), _Users(w)).deleteAccount(
      password: 'x',
      deleteCharacters: () => w.step('personaggi', () => w.characters = false),
    );

void main() {
  test('ordine: rete, accesso, personaggi, profilo, account per ultimo, uscita', () async {
    final w = _World();
    await _delete(w);
    expect(w.log, ['rete', 'accesso', 'personaggi', 'profilo', 'account', 'uscita']);
    expect([w.characters, w.profile, w.account, w.signedIn], [false, false, false, false]);
  });

  test('senza connessione non parte e non cancella niente', () async {
    final w = _World()..online = false;
    await expectLater(_delete(w), throwsA(isA<AccountOfflineException>()));
    expect(w.log, ['rete']);
    expect([w.characters, w.profile, w.account], [true, true, true]);
  });

  test('accesso non confermato (password sbagliata): non si cancella niente', () async {
    final w = _World()..failOnceAt = 'accesso';
    await expectLater(_delete(w), throwsStateError);
    expect([w.characters, w.profile, w.account], [true, true, true]);
  });

  for (final where in ['personaggi', 'profilo', 'account']) {
    test('interrotta a "$where": l\'account c\'è ancora, si rientra e si riprova', () async {
      final w = _World()..failOnceAt = where;
      await expectLater(_delete(w), throwsStateError);
      expect(w.account, isTrue); // si può ancora entrare
      await _delete(w); // nuovo tentativo dall'inizio: i passi già fatti non danno errore
      expect([w.characters, w.profile, w.account], [false, false, false]);
    });
  }
}
