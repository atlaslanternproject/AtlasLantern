// Azioni di accesso usate dalle pagine: login con email, Google, registrazione, uscita.
// L'accesso è SOLO con email (Decisione A, 24/11/2026): l'username è solo il nome visibile.
// Dopo ogni azione la pagina giusta la sceglie il router, non questo file.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../core/firebase/firestore_offline.dart';
import '../../characters/data/portrait_outbox.dart';
import '../../characters/data/save_issue_store.dart';
import '../data/deletion_marker.dart';
import 'deletion_pending_provider.dart';
import '../domain/account_deletion.dart';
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
    // F5.2: anche la copia di Firestore sul dispositivo (sul sito la pagina si ricarica).
    afterSignOut: () async {
      await wipeDeviceData();
      await FirestoreLocalCache(FirebaseFirestore.instance).clear();
      await ref.read(appRestartProvider)();
    },
    // F5.2: modifiche non ancora online o rifiutate dal server → avviso all'uscita.
    hasUnsynced: () async =>
        (await ref.read(saveIssuesProvider.notifier).loaded()).isNotEmpty ||
        await hasPendingPortraits() ||
        await FirestoreLocalCache(FirebaseFirestore.instance).hasUnsyncedWrites(),
    // Eliminazione interrotta tra profilo e account: segno sul dispositivo (22/12/2026).
    deletionMarker: ref.watch(deletionMarkerProvider),
  );
});

class AuthController {
  AuthController(this._repository, this._userRepository, {this.afterSignOut, this.hasUnsynced, this.deletionMarker});

  final AuthRepository _repository;
  final UserRepository _userRepository;

  /// Cosa fare dopo l'uscita o l'eliminazione dell'account (pulizia del dispositivo).
  final Future<void> Function()? afterSignOut;

  /// Ci sono modifiche non ancora online (o rifiutate)? Senza: sempre no.
  final Future<bool> Function()? hasUnsynced;

  /// Segno "eliminazione a metà" (../data/deletion_marker.dart); null = nessun segno.
  final DeletionMarker? deletionMarker;

  /// F5.2 — da chiedere PRIMA di uscire: se sì, l'interfaccia avvisa
  /// ("Riconnettiti e riprova" / "Esci comunque").
  Future<bool> hasUnsyncedChanges() async => await hasUnsynced?.call() ?? false;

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

  /// S13 + F5.2 — eliminazione dell'account dall'app. Ordine e ripetibilità in
  /// ../domain/account_deletion.dart: connessione, nuovo accesso (password o Google),
  /// personaggi, altri dati, profilo + username, account per ultimo, uscita.
  /// Senza rete lancia AccountOfflineException e non cancella niente.
  /// [deleteCharacters]: i personaggi (solo con le regole F5.2 pubblicate);
  /// [deleteExtraData]: altri dati (es. il ritratto su Storage).
  Future<void> deleteAccount({
    String? password,
    Future<void> Function()? deleteCharacters,
    Future<void> Function()? deleteExtraData,
  }) =>
      runAccountDeletion(AccountDeletionSteps(
        checkOnline: _userRepository.ensureOnline,
        reauthenticate: () => _repository.reauthenticate(password: password),
        deleteCharacters: deleteCharacters ?? _nothing,
        deleteExtraData: deleteExtraData ?? _nothing,
        // Prima del profilo il segno: se poi si interrompe, al rientro si propone di finire.
        deleteProfile: () async {
          final uid = deletionMarker == null ? null : _repository.currentUser?.uid;
          if (uid != null) await deletionMarker!.mark(uid);
          await _userRepository.deleteProfile();
        },
        deleteUser: () async {
          await _repository.deleteCurrentUser();
          await deletionMarker?.clear(); // account cancellato: il segno non serve più
        },
        signOut: () async {
          await _repository.signOut();
          await afterSignOut?.call();
        },
      ));

  static Future<void> _nothing() async {}

  Future<void> sendPasswordReset({required String email}) {
    return _repository.sendPasswordReset(email: email.trim());
  }

  Future<void> logout() async {
    await _repository.signOut();
    await afterSignOut?.call();
  }
}
