// COMPENDIO — perché un incantesimo NON ha dati di tiro (29/12/2026, Parte 6). Ogni incantesimo
// SRD ha o la sua voce SAZ (spell_actions) o un motivo in
// assets/compendium/checks/spell_roll_reasons.json (dati di controllo scritti a mano, solo codici):
//   noRoll   niente da tirare (l'effetto è descritto dal testo)
//   flat     numero fisso, niente dadi (es. punti ferita pari al modificatore)
//   table    si tira su una tabella del testo
//   weapon   si tira con l'arma (il trucchetto cambia il tiro dell'arma)
//   creature i tiri sono nella scheda della creatura o della forma
//   choice   effetti a scelta, ognuno con il suo tiro (nel testo)
//   special  tiri particolari (tempo, condizioni del mondo) lasciati al testo
// Lo usano il test della copertura (339 su 339) e la pagina "Cosa manca". Solo Dart puro.
import 'dart:convert';

const List<String> spellRollReasonCodes = ['noRoll', 'flat', 'table', 'weapon', 'creature', 'choice', 'special'];

const String spellRollReasonsAsset = 'assets/compendium/checks/spell_roll_reasons.json';

/// Motivi dal file (codice incantesimo → codice del motivo). Codici sconosciuti: scartati.
Map<String, String> parseSpellRollReasons(String json) {
  final m = (jsonDecode(json) as Map)['reasons'] as Map? ?? const {};
  return {
    for (final MapEntry(:key, :value) in m.entries)
      if (spellRollReasonCodes.contains(value)) '$key': '$value',
  };
}
