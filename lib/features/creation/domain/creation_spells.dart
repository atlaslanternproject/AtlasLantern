// CREAZIONE GUIDATA — passo 7 INCANTESIMI: consigliati della classe e tocco su un incantesimo.
// Quanti e quali si scelgono: creation_choices.dart (REG067, REG069). Solo Dart puro.
import '../../../rules/rules.dart';

/// Aggiunge o toglie [id] da [picks], senza superare [max].
List<String> toggleSpell(List<String> picks, String id, int max) => picks.contains(id)
    ? [for (final x in picks) if (x != id) x]
    : (picks.length < max ? [...picks, id] : picks);

/// Consigliati dal testo SRD della classe per la scelta [choiceId] ('cantrips', 'book',
/// 'prepared'), solo se sono TUTTI fra le voci [from] che si vedono (se no la riga non compare).
List<String> recommendedSpells(ClassData? cls, String choiceId, List<String> from) {
  final l = cls?.recommended[choiceId] ?? const [];
  return l.every(from.contains) ? l : const [];
}
