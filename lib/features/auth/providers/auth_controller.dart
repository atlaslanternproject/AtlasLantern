import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/repositories/auth_repository.dart';
import 'auth_provider.dart';


final authControllerProvider =
    Provider<AuthController>((ref) {
  final repository = ref.watch(authRepositoryProvider);

  return AuthController(repository);
});


class AuthController {
  final AuthRepository _repository;

  AuthController(this._repository);


  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _repository.signInWithEmail(
      email: email,
      password: password,
    );
  }


  Future<UserCredential?> loginWithGoogle() async {
    return await _repository.signInWithGoogle();
  }


  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    final credential =
        await _repository.registerWithEmail(
          email: email,
          password: password,
        );

    await credential.user?.sendEmailVerification();

    return credential;
  }


  Future<void> logout() async {
    await _repository.signOut();
  }
}