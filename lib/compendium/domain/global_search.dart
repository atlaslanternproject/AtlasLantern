// RICERCA OVUNQUE (mockup 28/12/2026, Mappa > lente): mette insieme
// - i risultati di oggi sui NOMI (search_index.dart: italiano, inglese, alias, codici,
//   errori di battitura), che restano uguali e vengono prima;
// - con "Anche nel testo", le frasi trovate dentro i testi (text_search.dart).
// Filtri "Cerca solo in": categoria (le sottoclassi contano come Classi) e classe
// (class_keys.dart). Gruppi: solo quelli che hanno risultati (niente campagne per ora).
// Le voci arrivano già filtrate per chi guarda (ospite = solo SRD approvate,
// visibleCompendiumProvider): qui non si aggiunge niente. Solo Dart puro.
import 'class_keys.dart';
import 'compendium_category.dart';
import 'compendium_entry.dart';
import 'search_index.dart';
import 'text_search.dart';

/// Gruppi dei risultati, nell'ordine in cui si mostrano.
enum SearchGroup { library, rules, inName, inText }

class SearchScope {
  const SearchScope({this.category, this.classKey});

  final CompendiumCategory? category;

  /// Parola della classe ('warlock'…), null = tutte.
  final String? classKey;

  bool get isEmpty => category == null && classKey == null;

  bool accepts(CompendiumEntry e) =>
      (category == null || searchCategoryOf(e) == category) && (classKey == null || classKeysOf(e).contains(classKey));
}

/// Categoria della Biblioteca di una voce; le sottoclassi stanno dentro "Classi".
CompendiumCategory? searchCategoryOf(CompendiumEntry e) =>
    CompendiumCategory.of(e) ?? (e.type == 'subclass' ? CompendiumCategory.classes : null);

/// Un risultato: la voce e, se c'è, la frase trovata nel testo.
class SearchResult {
  const SearchResult(this.entry, {this.hit});

  final CompendiumEntry entry;
  final TextHit? hit;
}

/// Risultati per gruppo (solo i gruppi non vuoti, in ordine).
Map<SearchGroup, List<SearchResult>> globalSearch(
  String query, {
  required SearchIndex names,
  TextSearchIndex? texts,
  SearchScope scope = const SearchScope(),
  int limit = 60,
}) {
  final byName = names.search(query, limit: 400).where(scope.accepts).take(limit).toList();
  final groups = <SearchGroup, List<SearchResult>>{};
  void add(SearchGroup g, SearchResult r) => groups.putIfAbsent(g, () => []).add(r);
  if (texts == null) {
    for (final e in byName) {
      add(searchCategoryOf(e) == CompendiumCategory.rules ? SearchGroup.rules : SearchGroup.library, SearchResult(e));
    }
    return groups;
  }
  final hits = texts.search(query, limit: 400).where((h) => scope.accepts(h.entry)).toList();
  final named = {for (final e in byName) e.id};
  for (final e in byName) {
    // "Anche nel testo": la prima frase della voce stessa, se c'è (non quella di un privilegio).
    add(SearchGroup.inName, SearchResult(e, hit: hits.where((h) => h.entry.id == e.id && h.section == null).firstOrNull));
  }
  for (final h in hits) {
    if (named.contains(h.entry.id) && h.section == null) continue;
    if ((groups[SearchGroup.inText]?.length ?? 0) >= limit) break;
    add(SearchGroup.inText, SearchResult(h.entry, hit: h));
  }
  return groups;
}
