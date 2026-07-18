import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth;

  AuthRepository(this._firebaseAuth);

  Stream<User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  User? get currentUser =>
      _firebaseAuth.currentUser;


  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }


  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }


  Future<UserCredential?> signInWithGoogle() async {

  print("GOOGLE LOGIN START");

  final GoogleSignInAccount? googleUser =
      await GoogleSignIn().signIn();

  print("ACCOUNT: $googleUser");

  if (googleUser == null) {
    print("ACCOUNT NULL");
    return null;
  }


  final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

  print("TOKEN: ${googleAuth.idToken}");


  final credential =
      GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

  print("CREDENTIAL CREATED");


  final result =
      await _firebaseAuth.signInWithCredential(
        credential,
      );

  print("FIREBASE USER: ${result.user}");

  return result;
}


  Future<void> signOut() async {

    await GoogleSignIn().signOut();

    await _firebaseAuth.signOut();

  }
}