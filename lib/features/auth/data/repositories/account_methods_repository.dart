// Metodi di accesso dell'account (Impostazioni > Account, 03/12/2026):
// cambio email con nuova verifica, aggiunta/rimozione di email+password e Google.
// Discord: arriva con la funzione sul server (functions/), qui niente.
// Lancia FirebaseAuthException: i codici diventano messaggi in domain/account_access.dart.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AccountMethodsRepository {
  AccountMethodsRepository(this._auth);

  final FirebaseAuth _auth;

  User get _user {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    return user;
  }

  /// Cambio email: nuovo accesso con la password, poi Firebase manda un link al
  /// NUOVO indirizzo; l'email cambia solo quando si apre il link.
  Future<void> changeEmail({required String newEmail, required String password}) async {
    final user = _user;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email ?? '', password: password),
    );
    await user.verifyBeforeUpdateEmail(newEmail.trim());
  }

  /// Aggiunge email+password a un account che entra solo con Google.
  Future<void> linkPassword(String password) async {
    final user = _user;
    await user.linkWithCredential(
      EmailAuthProvider.credential(email: user.email ?? '', password: password),
    );
  }

  /// Aggiunge Google. Sul web: finestra di Google; nell'app: google_sign_in.
  /// false = finestra chiusa dall'utente.
  Future<bool> linkGoogle() async {
    final user = _user;
    if (kIsWeb) {
      try {
        await user.linkWithPopup(
          GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
        );
        return true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request') {
          return false;
        }
        rethrow;
      }
    }
    final googleSignIn = GoogleSignIn();
    await googleSignIn.signOut();
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) return false;
    final auth = await googleUser.authentication;
    await user.linkWithCredential(GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    ));
    return true;
  }

  /// Toglie un metodo. Il controllo "non l'ultimo" è in canRemoveMethod.
  Future<void> unlink(String providerId) async {
    await _user.unlink(providerId);
    await _auth.currentUser?.reload();
  }
}
