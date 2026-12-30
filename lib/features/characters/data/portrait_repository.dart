// PERSONAGGI — ritratti su Cloud Storage (30/12/2026): UN file per personaggio in
// users/{uid}/characters/{id del personaggio}. Li vede, scrive e cancella solo il proprietario
// (storage.rules). Il JPEG arriva già ritagliato e ridotto a 512 px (core/media/pick_image_flow.dart),
// come il ritratto del profilo, con lo stesso limite di 1 MB.
// Si usa solo con FeatureFlags.characterPortraitsEnabled (regole Storage pubblicate).
// Se cambia il percorso: cambiarlo anche in storage.rules e nelle prove dell'emulatore.
import 'dart:async';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import '../../profile/data/profile_photo_repository.dart' show PhotoError, PhotoException, maxPhotoBytes;

/// Attesa massima di un invio: senza rete Storage riproverebbe per 10 minuti senza dire niente.
const Duration _patience = Duration(seconds: 60);

class PortraitRepository {
  PortraitRepository(this._storage);

  final FirebaseStorage _storage;

  Reference _folder(String uid) => _storage.ref('users/$uid/characters');

  /// Personaggi di [uid] che hanno un ritratto (una sola richiesta per tutto l'elenco).
  Future<Set<String>> list(String uid) async => {for (final f in (await _folder(uid).listAll()).items) f.name};

  Future<String> url(String uid, String id) => _folder(uid).child(id).getDownloadURL();

  Future<void> upload(String uid, String id, Uint8List jpeg) async {
    if (jpeg.length >= maxPhotoBytes) throw const PhotoException(PhotoError.tooBig);
    final task = _folder(uid).child(id).putData(jpeg, SettableMetadata(contentType: 'image/jpeg', cacheControl: 'no-cache'));
    await task.timeout(_patience, onTimeout: () {
      task.cancel().ignore();
      throw TimeoutException('ritratto', _patience);
    });
  }

  /// Nessun errore se il ritratto non c'è.
  Future<void> delete(String uid, String id) async {
    try {
      await _folder(uid).child(id).delete().timeout(_patience);
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  /// Tutti i ritratti dell'account (eliminazione dell'account).
  Future<void> deleteAll(String uid) async {
    for (final id in await list(uid)) {
      await delete(uid, id);
    }
  }
}
