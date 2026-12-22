// Accesso con Discord, parte nell'app (solo calcoli + salvataggio sul dispositivo).
// Andata: si salva un codice casuale ([state]) e la modalità, poi si apre la pagina
// di Discord nella stessa scheda. Ritorno: discord_redirect_startup.dart controlla
// che il codice casuale sia lo stesso (protezione da link falsi) e chiama il server.
// Client ID e indirizzo di ritorno NON sono segreti (il segreto è solo sul server).
// Android (DA FARE quando si pubblica l'app): serve un indirizzo di ritorno che apra
// l'app (App Links su atlaslantern.web.app + assetlinks.json, oppure uno schema
// "atlas://"), registrato anche nel portale sviluppatori di Discord.
import 'dart:convert';
import 'dart:math';

const String discordClientId = '1578088963900448988';
const String discordRedirectPath = '/auth/discord/callback';
const String discordRedirectUri = 'https://atlaslantern.web.app$discordRedirectPath';

/// Chiave sul dispositivo: "partito verso Discord" (state + modalità).
const String discordPendingKey = 'discord_pending';

/// Modalità: entrare / collegare all'account già aperto.
enum DiscordMode { signin, link }

/// Codice casuale di 32 caratteri per [state].
String newDiscordState([Random? random]) {
  final r = random ?? Random.secure();
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(32, (_) => chars[r.nextInt(chars.length)]).join();
}

/// Indirizzo della pagina di Discord (permessi: identify email).
Uri discordAuthorizeUri(String state) => Uri.https('discord.com', '/oauth2/authorize', {
      'client_id': discordClientId,
      'response_type': 'code',
      'redirect_uri': discordRedirectUri,
      'scope': 'identify email',
      'state': state,
      'prompt': 'consent',
    });

String encodePending(String state, DiscordMode mode) =>
    jsonEncode({'state': state, 'mode': mode.name});

/// Ritorno da Discord: (codice, modalità) se tutto torna, altrimenti un codice
/// d'errore (es. 'discord/state-mismatch', 'discord/access_denied').
({String? code, DiscordMode? mode, String? error}) readDiscordCallback(
    Uri uri, String? pendingJson) {
  if (uri.path != discordRedirectPath) return (code: null, mode: null, error: null);
  final params = uri.queryParameters;
  if (params['error'] != null) {
    return (code: null, mode: null, error: 'discord/${params['error']}');
  }
  Map<String, dynamic>? pending;
  try {
    pending = pendingJson == null ? null : jsonDecode(pendingJson) as Map<String, dynamic>;
  } on FormatException {
    pending = null;
  }
  if (pending == null || pending['state'] != params['state'] || params['code'] == null) {
    return (code: null, mode: null, error: 'discord/state-mismatch');
  }
  final mode = pending['mode'] == DiscordMode.link.name ? DiscordMode.link : DiscordMode.signin;
  return (code: params['code'], mode: mode, error: null);
}
