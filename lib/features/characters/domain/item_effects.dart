// PERSONAGGI — cosa fa un oggetto quando lo usi, da MOSTRARE (F5.6, 22/12/2026).
// Per ora solo la Pozione di guarigione: "recuperi 2d4 + 2 punti ferita" (SRD 5.2.1,
// Potion of Healing, verificato sul testo della voce OBJ072 in tool/compendium/source).
// L'app mostra la formula e NON tira i dadi né cambia i PF (la scheda completa arriverà):
// li tira il giocatore, decide il DM. Dato scritto qui e non nel pacchetto per non far
// tornare la voce "da rivedere" (DA-CONFERMARE n. 37: spostarlo nei dati del compendio).
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';
import 'item_stats.dart';

/// Dadi di guarigione per codice dell'oggetto (se una formula è sbagliata: cambiarla qui).
const Map<String, String> healingDice = {'OBJ072': '2d4+2'};

/// Quante righe tornerebbero piene dopo [event] (per il messaggio dei Riposi).
int rechargeableCount(Character before, Character after) => [
      for (final e in before.play.items.entries)
        if (e.value.chargesLeft != null && after.play.items[e.key]?.chargesLeft == null) e.key,
    ].length;

/// La riga [itemId] fa luce (REG037) e quanti minuti dura; null se no.
int? lightDuration(Character c, String itemId, CatalogLookup lookup) {
  final item = c.play.items[itemId];
  return item == null ? null : statsOf(item, lookup)?.lightMinutes;
}

/// Il timer della luce della riga (null = spenta o non fa luce).
LightTimer? lightTimerOf(Character c, String itemId, CatalogLookup lookup) {
  final total = lightDuration(c, itemId, lookup);
  final left = c.play.items[itemId]?.lightMinutesLeft;
  if (total == null || left == null) return null;
  return LightTimer(durationMinutes: total, remainingMinutes: left.clamp(0, total));
}
