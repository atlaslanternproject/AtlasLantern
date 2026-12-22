// PERSONAGGI — una modifica NON salvata online (F5.2, 22/12/2026, caso "salvataggio
// rifiutato" del proprietario). Non si perde mai in silenzio: resta sul dispositivo con il
// personaggio com'era prima e com'è dopo la modifica, e il motivo, finché l'utente non
// decide (Riprova / Lascia stare). Anche l'uscita avvisa se ce n'è qualcuna.
// Motivi (tradotti a schermo da save_issue_message.dart):
// - 'invalid:<problema>': l'app non l'ha mandata, i dati non rispettano i limiti
//   (character_validation.dart);
// - 'permission-denied': il server l'ha rifiutata (accesso scaduto, regole non aggiornate);
// - altro codice: errore del server o della rete.
// [isNew] (F5.3): era la CREAZIONE del personaggio; "Riprova" lo scrive di nuovo per intero.
// Solo Dart puro.
import 'character.dart';
import 'character_codec.dart';

/// Motivo "dati non validi": seguito da ':' e dal codice del problema.
const String saveIssueInvalid = 'invalid';

/// Massimo di modifiche non salvate ricordate (le più vecchie escono per prime).
const int maxSaveIssues = 20;

class SaveIssue {
  const SaveIssue({
    required this.characterId,
    required this.before,
    required this.after,
    required this.reason,
    required this.at,
    this.isNew = false,
  });

  final String characterId;
  final Character before;
  final Character after;
  final String reason;
  final DateTime at;

  /// true = non si era salvata la creazione del personaggio.
  final bool isNew;

  String get characterName => after.base.name;

  Json toJson() => {
        'characterId': characterId,
        'before': encodeCharacter(before),
        'after': encodeCharacter(after),
        'reason': reason,
        'at': at.toIso8601String(),
        if (isNew) 'isNew': true,
      };

  static SaveIssue? fromJson(Object? j) {
    if (j is! Map || j['characterId'] is! String || j['before'] is! Map || j['after'] is! Map) return null;
    final id = j['characterId'] as String;
    Json map(Object? v) => {for (final e in (v as Map).entries) '${e.key}': e.value};
    return SaveIssue(
      characterId: id,
      before: decodeCharacter(id, map(j['before'])),
      after: decodeCharacter(id, map(j['after'])),
      reason: '${j['reason']}',
      at: DateTime.tryParse('${j['at']}') ?? DateTime(2026),
      isNew: j['isNew'] == true,
    );
  }
}
