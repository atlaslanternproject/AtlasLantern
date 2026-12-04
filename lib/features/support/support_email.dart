// Email di assistenza (come AmaterasuTrip): "Segnala un problema" e "Suggerisci
// un'idea" aprono l'app di posta con un'email già compilata (oggetto + versione,
// build, lingua, piattaforma). Nessun dato salvato su Firebase, nessuna email o
// codice dell'utente nel testo. Indirizzo scelto dal proprietario (01/12/2026).
// Dal 03/12/2026 anche "Segnala un problema di sicurezza"; il modulo che prepara
// l'email è in settings/presentation/widgets/information/support_form.dart.
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Indirizzo pubblico di assistenza (è nel repository pubblico: deciso dal proprietario).
const String supportEmailAddress = 'atlaslanternproject@gmail.com';

/// bug = problema, idea = suggerimento, security = problema di sicurezza (03/12/2026).
enum SupportKind { bug, idea, security }

/// Costruisce l'indirizzo "mailto:" (separato per poterlo testare).
Uri supportEmailUri({required String subject, required String body}) {
  final query = [
    'subject=${Uri.encodeComponent(subject)}',
    'body=${Uri.encodeComponent(body)}',
  ].join('&');
  return Uri(scheme: 'mailto', path: supportEmailAddress, query: query);
}

/// Righe tecniche in fondo all'email (aiutano a capire il problema).
String supportTechnicalInfo({
  required String version,
  required String build,
  required String languageCode,
}) {
  final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
  return 'AtlasLantern $version ($build) · $languageCode · $platform';
}

/// Apre l'app di posta; false se non c'è un'app di posta disponibile.
Future<bool> openSupportEmail(Uri uri) => launchUrl(uri);
