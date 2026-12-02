// Ritratto del profilo su Cloud Storage (sotto-passo 8): un solo file per utente
// in users/{uid}/profile/avatar. L'immagine viene rimpicciolita PRIMA dell'invio
// (image_picker: 512 px, qualità 80) e non può superare maxPhotoBytes (come storage.rules).
// Attivo solo con Storage acceso in console e regole pubblicate (FeatureFlags.profilePhotoEnabled).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Limite di dimensione: deve restare uguale a storage.rules (1 MB).
const int maxPhotoBytes = 1024 * 1024;

/// Lato massimo dell'immagine dopo il ridimensionamento.
const double photoMaxSide = 512;

enum PhotoError { tooBig, notAnImage, failed }

class PhotoException implements Exception {
  const PhotoException(this.error);
  final PhotoError error;
}

/// Tipo dell'immagine ammesso dalle regole, oppure null.
String? allowedPhotoType(String? mimeType) {
  const allowed = ['image/jpeg', 'image/png', 'image/webp'];
  return allowed.contains(mimeType) ? mimeType : null;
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

  /// Apre la galleria / la scelta del file; null se l'utente annulla.
  Future<XFile?> pickPhoto() {
    return ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: photoMaxSide,
      maxHeight: photoMaxSide,
      imageQuality: 80,
    );
  }

  Future<void> uploadPhoto(XFile file) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const PhotoException(PhotoError.failed);
    final type = allowedPhotoType(file.mimeType) ??
        (file.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
    final bytes = await file.readAsBytes();
    if (bytes.length >= maxPhotoBytes) throw const PhotoException(PhotoError.tooBig);
    // no-cache: il browser ricontrolla la foto (il nome del file non cambia mai).
    await _avatar(uid).putData(
      bytes,
      SettableMetadata(contentType: type, cacheControl: 'no-cache'),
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
