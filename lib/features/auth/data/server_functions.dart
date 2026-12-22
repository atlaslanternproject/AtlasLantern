// Chiamate alle funzioni sul server di Atlas (functions/, zona europe-west1).
// Attive solo con FeatureFlags.serverFunctionsPublished (dopo l'ok e la pubblicazione).
// Una chiamata solo quando l'utente preme un pulsante: mai in cicli.
import 'package:cloud_functions/cloud_functions.dart';

class ServerFunctions {
  ServerFunctions([FirebaseFunctions? functions])
      : _functions = functions ?? FirebaseFunctions.instanceFor(region: 'europe-west1');

  final FirebaseFunctions _functions;

  /// Entrare con Discord: restituisce il "biglietto" per FirebaseAuth.signInWithCustomToken.
  Future<String> discordSignIn(String code) async {
    final result = await _functions
        .httpsCallable('discordAuth')
        .call<Map<String, dynamic>>({'mode': 'signin', 'code': code});
    return result.data['token'] as String;
  }

  /// Collegare Discord all'account già aperto.
  Future<void> discordLink(String code) =>
      _functions.httpsCallable('discordAuth').call({'mode': 'link', 'code': code});

  /// Scollegare Discord (il server rifiuta se è l'unico metodo).
  Future<void> discordUnlink() =>
      _functions.httpsCallable('discordAuth').call({'mode': 'unlink'});

  /// "Esci da tutti i dispositivi".
  Future<void> revokeSessions() => _functions.httpsCallable('revokeSessions').call();

  /// Lista del gruppo (solo il proprietario): azione 'list' | 'add' (username) |
  /// 'remove' (uid). Restituisce la lista aggiornata: [(uid, username)].
  Future<List<(String, String)>> groupMembers(String action, {String? username, String? uid}) async {
    final result = await _functions.httpsCallable('groupMembers').call<Map<String, dynamic>>(
        {'action': action, 'username': ?username, 'uid': ?uid});
    return [
      for (final m in (result.data['members'] as List? ?? const []))
        ('${(m as Map)['uid']}', '${m['username']}'),
    ];
  }

  /// Modalità sviluppatore: true solo per il proprietario (controllo sul server).
  Future<bool> devModeAllowed() async {
    final result =
        await _functions.httpsCallable('devModeCheck').call<Map<String, dynamic>>();
    return result.data['allowed'] == true;
  }
}
