// Fornisce Firebase Auth e il repository di accesso al resto dell'app (Riverpod).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/account_methods_repository.dart';
import '../data/repositories/auth_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(firebaseAuthProvider));
});

/// Metodi di accesso dell'account (Impostazioni > Account).
final accountMethodsRepositoryProvider = Provider<AccountMethodsRepository>((ref) {
  return AccountMethodsRepository(ref.watch(firebaseAuthProvider));
});
