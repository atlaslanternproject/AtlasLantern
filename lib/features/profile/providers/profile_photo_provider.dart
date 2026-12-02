// Fornisce il repository del ritratto e l'indirizzo dell'immagine attuale.
// Si legge solo quando la voce è attiva (FeatureFlags.profilePhotoEnabled):
// con Storage spento non parte nessuna chiamata.
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/feature_flags.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/profile_photo_repository.dart';

final profilePhotoRepositoryProvider = Provider<ProfilePhotoRepository>((ref) {
  return ProfilePhotoRepository(
    FirebaseStorage.instance,
    ref.watch(firebaseAuthProvider),
  );
});

final profilePhotoUrlProvider = FutureProvider<String?>((ref) async {
  if (!FeatureFlags.profilePhotoEnabled) return null;
  return ref.watch(profilePhotoRepositoryProvider).photoUrl();
});
