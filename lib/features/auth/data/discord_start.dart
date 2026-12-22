// Partenza verso Discord (pulsante "Accedi con Discord" o "Aggiungi" in Account):
// salva il codice casuale e la modalità, poi apre la pagina di Discord nella stessa
// scheda del sito. Il ritorno lo legge discord_redirect_startup.dart all'avvio.
// Solo sito per ora: nell'app Android serve prima l'indirizzo di ritorno (discord_oauth.dart).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/feature_flags.dart';
import 'discord_oauth.dart';

/// true se il pulsante Discord può partire davvero (altrimenti "in arrivo").
bool get discordAvailable => FeatureFlags.serverFunctionsPublished && kIsWeb;

Future<void> startDiscord(DiscordMode mode) async {
  final state = newDiscordState();
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(discordPendingKey, encodePending(state, mode));
  await launchUrl(discordAuthorizeUri(state), webOnlyWindowName: '_self');
}
