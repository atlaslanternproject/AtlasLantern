// REVISIONE COMPENDIO — logica degli elenchi (08/12/2026), senza widget:
// - stato di una voce = revisione sul dispositivo se c'è, altrimenti quello del pacchetto;
// - filtri: Da rivedere / Approvate / Da correggere;
// - "una voce alla volta": dopo Approva o Da correggere si apre la prossima da rivedere;
// - filtri in più: EntryFilters (domain/entry_filters.dart), gli stessi del compendio.
import '../../data/review_store.dart';
import '../../domain/compendium_entry.dart';
export '../../domain/entry_filters.dart';

enum ReviewFilter { toReview, approved, toFix }

/// Stato attuale: 'approvata', 'da_correggere' o null (= bozza da rivedere).
String? effectiveStatus(CompendiumEntry e, Map<String, EntryReview> local) =>
    local[e.id]?.status ?? (e.isApproved ? reviewApproved : null);

bool matchesFilter(CompendiumEntry e, Map<String, EntryReview> local, ReviewFilter f) =>
    switch (effectiveStatus(e, local)) {
      reviewApproved => f == ReviewFilter.approved,
      reviewToFix => f == ReviewFilter.toFix,
      _ => f == ReviewFilter.toReview,
    };

/// Ordine stabile: per codice (CAN, CND, SPL… e numero).
List<CompendiumEntry> sortedEntries(Iterable<CompendiumEntry> all) => all.toList()..sort((a, b) => a.id.compareTo(b.id));

/// Prossima voce da rivedere dopo [currentId] (ricomincia dall'inizio), o null.
String? nextToReview(List<CompendiumEntry> sorted, Map<String, EntryReview> local, String currentId) {
  final todo = sorted.where((e) => e.id != currentId && matchesFilter(e, local, ReviewFilter.toReview)).toList();
  if (todo.isEmpty) return null;
  return todo.firstWhere((e) => e.id.compareTo(currentId) > 0, orElse: () => todo.first).id;
}
