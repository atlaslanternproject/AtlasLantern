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
  /// Web: finestra popup di Firebase (serve il dominio tra i "Domini autorizzati"
  /// di Authentication). Telefono: pacchetto google_sign_in (invariato).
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

  Future<void> sendPasswordReset({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    // Sul web google_sign_in non si usa (accesso con popup di Firebase).
    if (!kIsWeb) await GoogleSignIn().signOut();
    await _firebaseAuth.signOut();
  }
}
