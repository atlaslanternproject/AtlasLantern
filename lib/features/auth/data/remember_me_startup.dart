// "Rimani connesso": all'avvio dell'app, se l'utente NON l'aveva scelto, lo fa uscire.
// Si esegue una sola volta, in main.dart, prima di mostrare l'app.
// (Prima lo faceva AuthGate a ogni costruzione della pagina.)
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/storage/remember_me_storage.dart';
import 'repositories/auth_repository.dart';

Future<void> applyRememberMeAtStartup(FirebaseAuth auth) async {
  // Il primo valore è l'utente ritrovato all'avvio (sul web arriva dopo un attimo).
  final user = await auth.authStateChanges().first;
  if (user == null) return;
  final rememberMe = await RememberMeStorage.load();
  if (!rememberMe) {
    await AuthRepository(auth).signOut();
  }
}
