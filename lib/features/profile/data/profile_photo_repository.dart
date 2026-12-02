// Ritratto del profilo su Cloud Storage: un solo file per utente in
// users/{uid}/profile/avatar. Riceve il JPEG già ritagliato (qualità 85, 512 px)
// dal componente unico core/media/pick_image_flow.dart e non può superare
// maxPhotoBytes (come storage.rules).
// Attivo solo con FeatureFlags.profilePhotoEnabled (Storage acceso, regole pubblicate).
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Limite di dimensione: deve restare uguale a storage.rules (1 MB).
const int maxPhotoBytes = 1024 * 1024;

enum PhotoError { tooBig, failed }

class PhotoException implements Exception {
  const PhotoException(this.error);
  final PhotoError error;
}

class ProfilePhotoRepository {
  ProfilePhotoRepository(this._storage, this._auth);

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  Reference _avatar(String uid) => _storage.ref('users/$uid/profile/avatar');

  /// Indirizzo dell'immagine, oppure null se non c'è ancora un ritratto.
  Future<String?> photoUrl() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    try {
      return await _avatar(uid).getDownloadURL();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return null;
      rethrow;
    }
  }

  /// Invia il ritratto: [jpeg] arriva sempre dal ritaglio (JPEG qualità 85).
  Future<void> uploadPhoto(Uint8List jpeg) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const PhotoException(PhotoError.failed);
    if (jpeg.length >= maxPhotoBytes) throw const PhotoException(PhotoError.tooBig);
    // no-cache: il browser ricontrolla la foto (il nome del file non cambia mai).
    await _avatar(uid).putData(
      jpeg,
      SettableMetadata(contentType: 'image/jpeg', cacheControl: 'no-cache'),
    );
  }

  /// Cancella il ritratto (anche quando si elimina l'account); nessun errore se non c'è.
  Future<void> deletePhoto() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _avatar(uid).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }
}
