// Azioni di accesso usate dalle pagine: login con email, Google, registrazione, uscita.
// L'accesso è SOLO con email (Decisione A, 24/11/2026): l'username è solo il nome visibile.
// Dopo ogni azione la pagina giusta la sceglie il router, non questo file.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/data/repositories/user_repository.dart';
import '../../profile/domain/username_rules.dart';
import '../../profile/providers/user_provider.dart';
import '../data/repositories/auth_repository.dart';
import '../../../app/restartable_app.dart';
import '../../../core/storage/device_wipe.dart';
import 'auth_provider.dart';

/// Codice dell'errore dell'invio della verifica alla registrazione (es. auth/...),
/// mostrato una volta dalla pagina "Verifica la tua email".
String? verificationSendError;

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(
    ref.watch(authRepositoryProvider),
    ref.watch(userRepositoryProvider),
    // Dopo l'uscita: dati del dispositivo cancellati e app riavviata pulita (09/12/2026).
    afterSignOut: () async {
      await wipeDeviceData();
      await ref.read(appRestartProvider)();
    },
  );
});

class AuthController {
  AuthController(this._repository, this._userRepository, {this.afterSignOut});

  final AuthRepository _repository;
  final UserRepository _userRepository;

  /// Cosa fare dopo l'uscita o l'eliminazione dell'account (pulizia del dispositivo).
  final Future<void> Function()? afterSignOut;

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _repository.signInWithEmail(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential?> loginWithGoogle() {
    return _repository.signInWithGoogle();
  }

  /// Sito da telefono (google_web_mode.dart): andata verso Google; il ritorno
  /// si legge all'avvio (google_redirect_startup.dart).
  Future<void> startGoogleRedirect() => _repository.startGoogleRedirect();

  /// Controllare l'username con UsernameRules PRIMA di chiamarlo.
  /// Se il nome viene preso da altri nel frattempo, l'account resta valido:
  /// dopo la verifica dell'email il router porta alla pagina "Crea username".
  Future<UserCredential> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final credential = await _repository.registerWithEmail(
      email: email.trim(),
      password: password,
    );
    // 04/12/2026: se l'invio fallisce l'account resta creato; il codice dell'errore
    // si mostra nella pagina di verifica (prima si perdeva: "l'email non arriva").
    try {
      await credential.user?.sendEmailVerification();
      verificationSendError = null;
    } on FirebaseAuthException catch (e) {
      verificationSendError = 'auth/${e.code}';
      debugPrint('Invio verifica non riuscito: ${e.code}');
    }
    try {
      await _userRepository.createUsername(username: username);
    } on UsernameException catch (e) {
      // Nessun dato personale nel log: solo il codice del problema.
      debugPrint('Username da scegliere dopo la verifica: ${e.error.name}');
    }
    return credential;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  /// S13 — eliminazione dell'account dall'app (come AmaterasuTrip):
  /// 1) nuovo accesso (password o Google), 2) profilo + username cancellati
  /// insieme, 3) utente cancellato da Firebase Auth. Poi il router porta al login.
  /// Funziona solo con le regole nuove pubblicate (FeatureFlags.accountRulesPublished).
  /// [deleteExtraData]: altri dati da cancellare dopo il nuovo accesso
  /// (es. il ritratto su Storage, sotto-passo 8).
  Future<void> deleteAccount({
    String? password,
    Future<void> Function()? deleteExtraData,
  }) async {
    await _repository.reauthenticate(password: password);
    if (deleteExtraData != null) await deleteExtraData();
    await _userRepository.deleteProfile();
    await _repository.deleteCurrentUser();
    await _repository.signOut();
    await afterSignOut?.call();
  }

  Future<void> sendPasswordReset({required String email}) {
    return _repository.sendPasswordReset(email: email.trim());
  }

  Future<void> logout() async {
    await _repository.signOut();
    await afterSignOut?.call();
  }
}
