// REVISIONE COMPENDIO — logica degli elenchi (08/12/2026), senza widget:
// - stato di una voce = revisione sul dispositivo se c'è, altrimenti quella già riportata
//   in reviews.json (F3, 09/12/2026), altrimenti quello del pacchetto;
// - "da riportare" = decisione sul dispositivo diversa da reviews.json;
// - filtri: Da rivedere / Approvate / Da correggere, e tipo (incantesimo, regola…);
// - "una voce alla volta": dopo Approva o Da correggere si apre la prossima da rivedere;
// - filtri in più: EntryFilters (domain/entry_filters.dart), gli stessi del compendio;
// - 24/12/2026: filtro Lotto per i dati di tiro degli incantesimi (spell_action) e filtro
//   Classe (la classe e le sue sottoclassi).
import '../../data/review_store.dart';
import '../../domain/compendium_entry.dart';
export '../../domain/entry_filters.dart';

enum ReviewFilter { toReview, approved, toFix }

/// Ordine dei tipi nel filtro della revisione (se ne arriva uno nuovo: aggiungerlo qui
/// e in compTypeName nei file di traduzione).
const List<String> reviewTypes = ['spell', 'condition', 'ability', 'skill', 'damage_type', 'coin', 'rule', 'item', 'tool',
    'weapon', 'weapon_property', 'weapon_mastery', 'armor', 'language', 'feat', 'background', 'spell_action', 'species', 'class', 'subclass', 'glossary', 'equipment_table'];

/// Lotti dei dati di tiro presenti (filtro "Lotto" della revisione, 24/12/2026).
List<int> spellActionBatches(Iterable<CompendiumEntry> all) =>
    ({for (final e in all) if (e.type == 'spell_action' && e.data['batch'] is int) e.data['batch']! as int}.toList()..sort());

/// La voce rientra nei lotti scelti (vuoto = tutti; solo i dati di tiro hanno un lotto).
bool matchesBatch(CompendiumEntry e, Set<int> batches) =>
    batches.isEmpty || (e.type == 'spell_action' && batches.contains(e.data['batch']));

/// Stato attuale: 'approvata', 'da_correggere' o null (= bozza da rivedere).
String? effectiveStatus(CompendiumEntry e, Map<String, EntryReview> local,
        [Map<String, EntryReview> shipped = const {}]) =>
    local[e.id]?.status ?? shipped[e.id]?.status ?? (e.isApproved ? reviewApproved : null);

/// Nota attuale ("Da correggere"), dal dispositivo o da reviews.json.
String? effectiveNote(String id, Map<String, EntryReview> local, Map<String, EntryReview> shipped) =>
    local.containsKey(id) ? local[id]!.note : shipped[id]?.note;

/// La decisione sul dispositivo non è ancora in reviews.json.
bool isPendingReport(String id, Map<String, EntryReview> local, Map<String, EntryReview> shipped) {
  final mine = local[id];
  if (mine == null) return false;
  final there = shipped[id];
  return there == null || there.status != mine.status || (there.note ?? '') != (mine.note ?? '');
}

/// Quante decisioni sono ancora da riportare.
int pendingReportCount(Map<String, EntryReview> local, Map<String, EntryReview> shipped) =>
    local.keys.where((id) => isPendingReport(id, local, shipped)).length;

bool matchesFilter(CompendiumEntry e, Map<String, EntryReview> local, ReviewFilter f,
        [Map<String, EntryReview> shipped = const {}]) =>
    switch (effectiveStatus(e, local, shipped)) {
      reviewApproved => f == ReviewFilter.approved,
      reviewToFix => f == ReviewFilter.toFix,
      _ => f == ReviewFilter.toReview,
    };

/// Ordine stabile: per codice (CAN, CND, SPL… e numero).
List<CompendiumEntry> sortedEntries(Iterable<CompendiumEntry> all) => all.toList()..sort((a, b) => a.id.compareTo(b.id));

/// Prossima voce da rivedere dopo [currentId] (ricomincia dall'inizio), o null.
String? nextToReview(List<CompendiumEntry> sorted, Map<String, EntryReview> local, String currentId,
    [Map<String, EntryReview> shipped = const {}]) {
  final todo =
      sorted.where((e) => e.id != currentId && matchesFilter(e, local, ReviewFilter.toReview, shipped)).toList();
  if (todo.isEmpty) return null;
  return todo.firstWhere((e) => e.id.compareTo(currentId) > 0, orElse: () => todo.first).id;
}

/// Classi presenti (filtro "Classe" della revisione, 24/12/2026), per codice.
List<CompendiumEntry> reviewClasses(Iterable<CompendiumEntry> all) => sortedEntries(all.where((e) => e.type == 'class'));

/// La voce è una delle classi scelte o una loro sottoclasse (vuoto = tutte le voci).
bool matchesClass(CompendiumEntry e, Set<String> classIds) =>
    classIds.isEmpty ||
    (e.type == 'class' && classIds.contains(e.id)) ||
    (e.type == 'subclass' && classIds.contains(e.data['class']));
