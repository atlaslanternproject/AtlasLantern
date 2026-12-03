// Dettagli del profilo oltre all'username (03/12/2026): per ora la biografia
// (campo "bio" in players/{uid}, massimo [maxBioLength] caratteri).
// Serve la regola V2 di firestore.rules (stesso limite): finché non è pubblicata,
// l'app la mostra "in arrivo" (FeatureFlags.accountRulesV2Published).
import 'package:cloud_firestore/cloud_firestore.dart';

/// Lunghezza massima della biografia: uguale in firestore.rules.
const int maxBioLength = 150;

class ProfileDetailsRepository {
  ProfileDetailsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _player(String uid) =>
      _firestore.collection('players').doc(uid);

  Future<String> readBio(String uid) async =>
      ((await _player(uid).get()).data()?['bio'] as String?) ?? '';

  /// Salva la bio (spazi in fondo tolti, tagliata a [maxBioLength]).
  Future<void> saveBio(String uid, String bio) {
    final clean = bio.trim();
    return _player(uid).update({
      'bio': clean.length > maxBioLength ? clean.substring(0, maxBioLength) : clean,
    });
  }
}
