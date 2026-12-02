// Ritorno da Google sul sito da telefono (google_web_mode.dart): si legge UNA volta,
// all'avvio dell'app (main.dart), perché al ritorno il sito si ricarica da capo.
// - riuscito: l'utente è dentro e il router porta avanti da solo;
// - errore o nessun risultato: il codice resta in [pendingGoogleRedirectError] e lo
//   mostra il riquadro di accesso (login_card.dart), dove l'utente arriva.
// Restituisce true se si stava tornando da Google: in quel caso main.dart NON applica
// "Rimani connesso" (altrimenti farebbe uscire subito chi è appena entrato).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'google_web_mode.dart';

/// Codice dell'errore del ritorno da Google (es. auth/...), letto una volta sola.
String? pendingGoogleRedirectError;

Future<bool> finishGoogleRedirectAtStartup(FirebaseAuth auth) async {
  if (!googleUsesRedirect) return false;
  final prefs = await SharedPreferences.getInstance();
  if (!(prefs.getBool(googleRedirectPendingKey) ?? false)) return false;
  await prefs.remove(googleRedirectPendingKey);
  try {
    final result = await auth.getRedirectResult();
    // Nessun utente: annullato su Google, o il browser ha perso il ritorno.
    if (result.user == null && auth.currentUser == null) {
      pendingGoogleRedirectError = 'auth/redirect-result-missing';
    }
  } on FirebaseException catch (e) {
    pendingGoogleRedirectError = 'auth/${e.code}';
  } catch (e) {
    pendingGoogleRedirectError = e.runtimeType.toString();
  }
  return true;
}
