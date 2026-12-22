// Ritorno da Discord sul sito: si legge UNA volta, all'avvio (main.dart), come per
// Google (google_redirect_startup.dart), perché la pagina si ricarica da capo.
// - entrare: il server dà un "biglietto" e si entra (signInWithCustomToken);
// - collegare: si aspetta l'utente già dentro, poi il server collega Discord;
// - errore: il codice resta in [pendingDiscordError] e lo mostra la pagina di
//   accesso o quella dell'account.
// Restituisce true se si stava tornando da Discord (main.dart salta "Rimani connesso").
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/feature_flags.dart';
import 'discord_oauth.dart';
import 'server_functions.dart';

/// Codice dell'errore del ritorno da Discord (es. functions/already-exists).
String? pendingDiscordError;

/// true se Discord è stato appena collegato (messaggio "Fatto" nell'account).
bool discordJustLinked = false;

Future<bool> finishDiscordRedirectAtStartup(FirebaseAuth auth, Uri uri) async {
  if (!FeatureFlags.serverFunctionsPublished || uri.path != discordRedirectPath) {
    return false;
  }
  final prefs = await SharedPreferences.getInstance();
  final pending = prefs.getString(discordPendingKey);
  await prefs.remove(discordPendingKey);
  final callback = readDiscordCallback(uri, pending);
  if (callback.error != null) {
    pendingDiscordError = callback.error;
    return true;
  }
  try {
    final server = ServerFunctions();
    if (callback.mode == DiscordMode.link) {
      // L'accesso salvato si ricarica da solo: si aspetta che sia pronto.
      await auth.authStateChanges().first;
      await server.discordLink(callback.code!);
      await auth.currentUser?.getIdToken(true); // aggiorna "discord: true"
      discordJustLinked = true;
    } else {
      await auth.signInWithCustomToken(await server.discordSignIn(callback.code!));
    }
  } on FirebaseFunctionsException catch (e) {
    // Il motivo preciso (es. already-other-profile) è nel messaggio del server.
    pendingDiscordError = 'functions/${e.message ?? e.code}';
  } on FirebaseException catch (e) {
    pendingDiscordError = 'auth/${e.code}';
  }
  return true;
}
