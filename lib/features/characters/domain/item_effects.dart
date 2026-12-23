// PERSONAGGI — cosa fa un oggetto quando lo usi, da MOSTRARE (F5.6, 22/12/2026).
// I dadi di guarigione (Pozione di guarigione "2d4+2") stanno nei dati della voce
// (campo "healing", letto da item_stats.dart: ItemStats.healingDice; spostati lì il
// 22/12/2026, DA-CONFERMARE n. 37). L'app mostra la formula e NON tira i dadi.
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';
import 'item_stats.dart';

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
