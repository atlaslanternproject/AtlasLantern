// COMPENDIO — cosa mostra l'elenco di una categoria (Q11-3, 08/12/2026). Solo Dart puro.
// Schede:
// - Consigliati per <classe>: le voci della classe scelta nel filtro Classe (quando ci
//   saranno i personaggi: classe, patrono e specie del personaggio attivo);
// - Scelti da me: i preferiti (★);
// - Tutti: tutte le voci.
// La classe scelta serve SOLO ai Consigliati; gli altri filtri valgono in tutte le schede.
// Poi l'ordinamento scelto (entry_sort.dart).
// [query] (22/12/2026, ricerca nella sottopagina): solo le voci il cui nome italiano o
// inglese contiene il testo scritto, senza badare a maiuscole e accenti (normalize di
// search_index.dart). Vale insieme a schede, filtri e ordinamento; tutto in memoria, offline.
import 'compendium_category.dart';
import 'compendium_choices.dart';
import 'compendium_entry.dart';
import 'entry_sort.dart';
import 'search_index.dart';

List<CompendiumEntry> browseEntries(
  Iterable<CompendiumEntry> all,
  CompendiumCategory category,
  CompendiumChoices choices,
  CompendiumHistory history, {
  required String lang,
  String query = '',
}) {
  final f = choices.filters;
  final q = normalize(query);
  final others = f.copyWith(cls: () => null); // la classe vale solo per i Consigliati
  final list = all.where((e) {
    if (!category.contains(e) || !others.matches(e) || !nameMatches(e, q)) return false;
    return switch (choices.tab) {
      CompendiumTab.recommended => f.cls != null && (e.data['classes'] as List?)?.contains(f.cls) == true,
      CompendiumTab.mine => choices.favorites.contains(e.id),
      CompendiumTab.all => true,
    };
  });
  return sortEntries(list, choices.sort, lang: lang, recent: history.recent, favorites: choices.favorites);
}

/// true se il nome italiano o inglese contiene [normalizedQuery] (già passata da normalize).
bool nameMatches(CompendiumEntry e, String normalizedQuery) =>
    normalizedQuery.isEmpty ||
    [e.name['it'], e.name['en']].any((n) => n != null && normalize(n).contains(normalizedQuery));

/// Numero di voci per categoria (per i riquadri dell'ingresso).
Map<CompendiumCategory, int> countByCategory(Iterable<CompendiumEntry> all) => {
  for (final c in CompendiumCategory.values) c: all.where(c.contains).length,
};
