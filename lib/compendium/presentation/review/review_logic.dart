// REVISIONE COMPENDIO — logica degli elenchi (08/12/2026), senza widget:
// - stato di una voce = revisione sul dispositivo se c'è, altrimenti quello del pacchetto;
// - filtri: Da rivedere / Approvate / Da correggere;
// - "una voce alla volta": dopo Approva o Da correggere si apre la prossima da rivedere;
// - filtri in più (ReviewFilters): fonte, livello, scuola, classe, testo italiano mancante.
import '../../data/review_store.dart';
import '../../domain/compendium_entry.dart';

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

/// Filtri in più della revisione (08/12/2026): null = tutti.
class ReviewFilters {
  const ReviewFilters({this.source, this.level, this.school, this.cls, this.missingItalian = false});

  final EntrySource? source;
  final int? level;
  final String? school;
  final String? cls;

  /// Solo le voci senza testo italiano (text.it vuoto).
  final bool missingItalian;

  ReviewFilters copyWith({
    EntrySource? Function()? source,
    int? Function()? level,
    String? Function()? school,
    String? Function()? cls,
    bool? missingItalian,
  }) =>
      ReviewFilters(
        source: source == null ? this.source : source(),
        level: level == null ? this.level : level(),
        school: school == null ? this.school : school(),
        cls: cls == null ? this.cls : cls(),
        missingItalian: missingItalian ?? this.missingItalian,
      );

  bool matches(CompendiumEntry e) =>
      (source == null || e.source == source) &&
      (level == null || e.data['level'] == level) &&
      (school == null || e.data['school'] == school) &&
      (cls == null || (e.data['classes'] as List?)?.contains(cls) == true) &&
      (!missingItalian || (e.text['it'] ?? '').trim().isEmpty);
}

/// Valori presenti nei dati (per riempire i menu dei filtri), in ordine.
List<T> valuesOf<T extends Comparable<Object>>(Iterable<CompendiumEntry> all, Iterable<T> Function(CompendiumEntry) of) =>
    ({for (final e in all) ...of(e)}.toList()..sort());
