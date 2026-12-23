// Profilo del giocatore su Firestore: collezioni `players` e `usernames`.
// - createUsername: prenota il nome e crea il profilo in UNA sola operazione (batch).
// - watchHasProfile: ascolta se il profilo esiste (una lettura + solo i cambiamenti).
// Le regole del nome sono in ../../domain/username_rules.dart;
// i controlli lato server sono in firestore.rules (vanno tenuti uguali).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../auth/domain/account_deletion.dart';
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
        .map((doc) {
          _alignEmail(doc);
          return doc.exists;
        });
  }

  /// V2 (04/12/2026): dopo un cambio email il profilo teneva quella vecchia.
  /// Si aggiorna SOLO se è diversa da quella dell'accesso: una scrittura, poi
  /// il prossimo aggiornamento trova le email uguali e non scrive più.
  /// Se fallisce (es. senza rete) si riprova al prossimo avvio: nessun errore all'utente.
  void _alignEmail(DocumentSnapshot<Map<String, dynamic>> doc) {
    final email = _auth.currentUser?.email;
    if (!FeatureFlags.accountRulesV2Published || !doc.exists || email == null) return;
    if (doc.data()?['email'] == email) return;
    doc.reference.update({'email': email}).catchError((Object _) {});
  }

  Future<String?> getUsernameFromUid({required String uid}) async {
    final snapshot = await _firestore.collection(_players).doc(uid).get();
    if (!snapshot.exists) return null;
    return snapshot.data()?['username'] as String?;
  }

  /// S13 — cambio username (richiede le regole nuove pubblicate).
  /// Un'unica operazione: nuovo nome prenotato, vecchio liberato, profilo aggiornato.
  /// Se cambia solo maiuscole/minuscole, si aggiorna solo il profilo.
  Future<void> changeUsername({required String newUsername}) async {
    final problem = UsernameRules.check(newUsername);
    if (problem != null) throw UsernameException(problem);
    final user = _auth.currentUser;
    if (user == null) throw const UsernameException(UsernameError.notSignedIn);
    final playerRef = _firestore.collection(_players).doc(user.uid);
    final oldKey = (await playerRef.get()).data()?['usernameLower'] as String?;
    if (oldKey == null) throw const UsernameException(UsernameError.notSignedIn);

    final name = UsernameRules.clean(newUsername);
    final key = UsernameRules.normalize(newUsername);
    final batch = _firestore.batch();
    if (key != oldKey) {
      final newRef = _firestore.collection(_usernames).doc(key);
      if ((await newRef.get()).exists) {
        throw const UsernameException(UsernameError.alreadyTaken);
      }
      batch.set(newRef, {
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.delete(_firestore.collection(_usernames).doc(oldKey));
    }
    batch.update(playerRef, {'username': name, 'usernameLower': key});
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const UsernameException(UsernameError.alreadyTaken);
      }
      rethrow;
    }
  }

  /// F5.2 — c'è la connessione? Una lettura del proprio profilo DAL SERVER; senza rete
  /// lancia [AccountOfflineException] (l'eliminazione dell'account non parte).
  Future<void> ensureOnline() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await _firestore.collection(_players).doc(user.uid).get(const GetOptions(source: Source.server));
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') throw const AccountOfflineException();
      rethrow;
    }
  }

  /// S13 — eliminazione dell'account: profilo e username cancellati INSIEME
  /// (le regole non permettono di lasciare un nome "orfano").
  /// F5.2: si può ripetere dopo un'interruzione (profilo già cancellato → non fa nulla)
  /// e legge dal SERVER, mai dalla copia sul dispositivo.
  Future<void> deleteProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final playerRef = _firestore.collection(_players).doc(user.uid);
    final snap = await playerRef.get(const GetOptions(source: Source.server));
    if (!snap.exists) return;
    final key = snap.data()?['usernameLower'] as String?;
    // V2: anche le impostazioni salvate sull'account. Solo con le regole V2
    // pubblicate (prima la cancellazione verrebbe rifiutata e bloccherebbe tutto).
    if (FeatureFlags.accountRulesV2Published) {
      await playerRef.collection('settings').doc('preferences').delete();
    }
    final batch = _firestore.batch();
    if (key != null) batch.delete(_firestore.collection(_usernames).doc(key));
    batch.delete(playerRef);
    await batch.commit();
  }
}
