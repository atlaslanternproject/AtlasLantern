// Regole dell'username (nome visibile del giocatore).
// Unico posto in cui sono scritte: le usano registrazione e creazione username.
// Le stesse regole sono ripetute lato server in firestore.rules (vanno tenute uguali).
// Se si cambia un limite qui, cambiarlo anche in firestore.rules.

/// Motivi per cui un username non va bene o non si può salvare.
enum UsernameError {
  tooShort,
  tooLong,
  invalidCharacters,
  alreadyTaken,
  alreadyHasUsername,
  notSignedIn,
}

/// Errore con codice: i messaggi a schermo si scelgono dal codice, mai dal testo.
class UsernameException implements Exception {
  const UsernameException(this.error);

  final UsernameError error;

  @override
  String toString() => 'UsernameException(${error.name})';
}

class UsernameRules {
  const UsernameRules._();

  // Limiti decisi dal proprietario il 01/12/2026.
  static const int minLength = 3;
  static const int maxLength = 20;

  // Solo lettere senza accenti, numeri e trattino basso.
  static final RegExp _allowed = RegExp(r'^[A-Za-z0-9_]+$');

  /// Toglie gli spazi all'inizio e alla fine (il nome mostrato).
  static String clean(String raw) => raw.trim();

  /// Chiave unica: maiuscole e minuscole valgono uguali ("Mario" = "mario").
  static String normalize(String raw) => clean(raw).toLowerCase();

  /// Restituisce il problema, oppure null se l'username va bene.
  static UsernameError? check(String raw) {
    final name = clean(raw);
    if (name.length < minLength) return UsernameError.tooShort;
    if (name.length > maxLength) return UsernameError.tooLong;
    if (!_allowed.hasMatch(name)) return UsernameError.invalidCharacters;
    return null;
  }
}
