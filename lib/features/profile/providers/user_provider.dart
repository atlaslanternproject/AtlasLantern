// Fornisce il repository del profilo giocatore al resto dell'app (Riverpod).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/repositories/profile_details_repository.dart';
import '../data/repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(
    FirebaseFirestore.instance,
    ref.watch(firebaseAuthProvider),
  );
});

/// Biografia e altri dettagli del profilo (profile_details_repository.dart).
final profileDetailsRepositoryProvider = Provider<ProfileDetailsRepository>((ref) {
  return ProfileDetailsRepository(FirebaseFirestore.instance);
});
