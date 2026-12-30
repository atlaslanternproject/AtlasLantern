// CREAZIONE — tabella d12 delle lingue standard (SRD 5.2.1 p. 20, REG068): ogni lingua ha nei dati
// il suo intervallo (data.roll {min, max}). Il Comune nella tabella ha "—" (lo sanno tutti): non
// esce mai. L'1 è la Lingua dei segni comune. Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';

/// Lingua uscita con [value] sul d12 (null = quel numero non è nella tabella).
String? rolledLanguage(Iterable<CompendiumEntry> languages, int value) {
  for (final e in languages) {
    if (e.data['roll'] case final Map r when value >= (r['min'] as num) && value <= (r['max'] as num)) return e.id;
  }
  return null;
}
