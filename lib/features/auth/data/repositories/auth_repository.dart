// Accesso a Firebase Authentication: email/password, Google, uscita.
// Nessuna regola di navigazione qui: dove andare lo decide solo il router
// (lib/app/router.dart + lib/features/auth/access/access_rules.dart).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  AuthRepository(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  /// Avvisa a ogni cambiamento dell'utente, anche dopo reload()
  /// (serve per accorgersi dell'email appena verificata).
  Stream<User?> get userChanges => _firebaseAuth.userChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// null se l'utente chiude la finestra di Google.
  /// Web da computer: finestra popup di Firebase (serve il dominio tra i "Domini
  /// autorizzati" di Authentication). Web da telefono: startGoogleRedirect
  /// (google_web_mode.dart). App: pacchetto google_sign_in.
  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) return _signInWithGooglePopup();
    final googleSignIn = GoogleSignIn();
    // Forza sempre la scelta dell'account Google.
    await googleSignIn.signOut();
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _firebaseAuth.signInWithCredential(credential);
  }

  /// Sito da telefono: si va alla pagina di Google; il sito si ricarica al ritorno
  /// e il risultato si legge all'avvio (google_redirect_startup.dart).
  Future<void> startGoogleRedirect() {
    return _firebaseAuth.signInWithRedirect(
      GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
    );
  }

  Future<UserCredential?> _signInWithGooglePopup() async {
    // Forza sempre la scelta dell'account Google.
    final provider = GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});
    try {
      return await _firebaseAuth.signInWithPopup(provider);
    } on FirebaseAuthException catch (e) {
      // Finestra chiusa dall'utente: come annullare sul telefono.
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return null;
      }
      rethrow; // es. 'popup-blocked': la pagina mostra "Riprova"
    }
  }

  /// Cambio password come AmaterasuTrip: prima un nuovo accesso con la password
  /// attuale (Firebase lo chiede per le operazioni delicate), poi la nuova.
  /// Lancia FirebaseAuthException (es. 'invalid-credential' se l'attuale è sbagliata).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: currentPassword),
    );
    await user.updatePassword(newPassword);
  }

  /// S13 — nuovo accesso prima di un'operazione delicata (eliminazione):
  /// con la password se data, altrimenti con Google (finestra sul web).
  Future<void> reauthenticate({String? password}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    if (password != null) {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email ?? '', password: password),
      );
    } else if (kIsWeb) {
      await user.reauthenticateWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );
    } else {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(code: 'popup-closed-by-user');
      }
      final auth = await googleUser.authentication;
      await user.reauthenticateWithCredential(GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      ));
    }
  }

  /// S13 — cancella l'utente da Firebase Authentication (dopo reauthenticate).
  Future<void> deleteCurrentUser() async {
    await _firebaseAuth.currentUser?.delete();
  }

  Future<void> sendPasswordReset({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    // Sul web google_sign_in non si usa (accesso con popup di Firebase).
    if (!kIsWeb) await GoogleSignIn().signOut();
    await _firebaseAuth.signOut();
  }
}
