// Profilo del giocatore su Firestore: collezioni `players` e `usernames`.
// - createUsername: prenota il nome e crea il profilo in UNA sola operazione (batch).
// - watchHasProfile: ascolta se il profilo esiste (una lettura + solo i cambiamenti).
// Le regole del nome sono in ../../domain/username_rules.dart;
// i controlli lato server sono in firestore.rules (vanno tenuti uguali).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/username_rules.dart';

class UserRepository {
  UserRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  // Nomi delle collezioni: se cambiano, cambiarli anche in firestore.rules.
  static const String _players = 'players';
  static const String _usernames = 'usernames';

  /// Lancia [UsernameException] con il codice del problema.
  Future<void> createUsername({required String username}) async {
    final problem = UsernameRules.check(username);
    if (problem != null) throw UsernameException(problem);

    final user = _auth.currentUser;
    if (user == null) {
      throw const UsernameException(UsernameError.notSignedIn);
    }

    final name = UsernameRules.clean(username);
    final key = UsernameRules.normalize(username);
    final nameRef = _firestore.collection(_usernames).doc(key);
    final playerRef = _firestore.collection(_players).doc(user.uid);

    // Controlli in anticipo solo per dare il messaggio giusto:
    // la vera protezione sono le regole sul server.
    if ((await playerRef.get()).exists) {
      throw const UsernameException(UsernameError.alreadyHasUsername);
    }
    if ((await nameRef.get()).exists) {
      throw const UsernameException(UsernameError.alreadyTaken);
    }

    // Nome e profilo insieme: o entrano tutti e due o nessuno.
    final batch = _firestore.batch();
    batch.set(nameRef, {
      'uid': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(playerRef, {
      'username': name,
      'usernameLower': key,
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      // Rifiutato dal server: quasi sempre qualcuno ha preso il nome un attimo prima.
      if (e.code == 'permission-denied') {
        throw const UsernameException(UsernameError.alreadyTaken);
      }
      rethrow;
    }
  }

  /// true se il giocatore [uid] ha già il profilo (e quindi l'username).
  Stream<bool> watchHasProfile(String uid) {
    return _firestore
        .collection(_players)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists);
  }

  Future<String?> getUsernameFromUid({required String uid}) async {
    final snapshot = await _firestore.collection(_players).doc(uid).get();
    if (!snapshot.exists) return null;
    return snapshot.data()?['username'] as String?;
  }
}
