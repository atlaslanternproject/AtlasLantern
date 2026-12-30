// COMPENDIO — ordinamento delle voci (Q11-3, 08/12/2026): nome A–Z, livello, scuola,
// ultimi aperti, preferiti prima. A parità si ordina per nome (nella lingua scelta,
// senza accenti), così l'ordine è sempre lo stesso. Le voci senza livello (Regole, F1)
// restano raggruppate per tipo: caratteristiche, abilità, tipi di danno, monete; gli
// oggetti (F4) per categoria (contenitori, luce e fuoco, consumabili…); i talenti (24/12/2026)
// per categoria nell'ordine dell'SRD (Origini, Generale, Stile di combattimento, Dono epico).
// Mostri (29/12/2026): per grado di sfida.
// Solo Dart puro.
import 'compendium_category.dart';
import 'compendium_entry.dart';
import 'feat_categories.dart';
import 'item_price.dart';
import 'monster.dart';
import 'search_index.dart' show normalize;

enum EntrySort { name, level, school, recent, favoritesFirst }

List<CompendiumEntry> sortEntries(
  Iterable<CompendiumEntry> entries,
  EntrySort sort, {
  required String lang,
  List<String> recent = const [],
  Set<String> favorites = const {},
}) {
  final names = {for (final e in entries) e.id: normalize(e.displayName(lang))};
  int byName(CompendiumEntry a, CompendiumEntry b) => names[a.id]!.compareTo(names[b.id]!);
  // Mostri (29/12/2026): il grado di sfida fa da livello (1/8 prima di 1/4…).
  double level(CompendiumEntry e) => e.type == monsterType ? (monsterCr(e) ?? 0) : ((e.data['level'] as num?)?.toDouble() ?? 0);
  int byLevel(CompendiumEntry a, CompendiumEntry b) {
    final c = level(a).compareTo(level(b));
    if (c != 0) return c;
    final k = _kinds.indexOf(a.type).compareTo(_kinds.indexOf(b.type));
    if (k != 0) return k;
    final g = _groups.indexOf('${a.data['category']}').compareTo(_groups.indexOf('${b.data['category']}'));
    return g != 0 ? g : byName(a, b);
  }

  // Posizione negli ultimi aperti (i mai aperti in fondo).
  int rank(CompendiumEntry e) {
    final i = recent.indexOf(e.id);
    return i < 0 ? recent.length : i;
  }

  final list = entries.toList();
  list.sort(switch (sort) {
    EntrySort.name => byName,
    EntrySort.level => byLevel,
    EntrySort.school => (a, b) {
      final c = '${a.data['school'] ?? ''}'.compareTo('${b.data['school'] ?? ''}');
      return c != 0 ? c : byLevel(a, b);
    },
    EntrySort.recent => (a, b) {
      final c = rank(a).compareTo(rank(b));
      return c != 0 ? c : byName(a, b);
    },
    EntrySort.favoritesFirst => (a, b) {
      final c = (favorites.contains(a.id) ? 0 : 1).compareTo(favorites.contains(b.id) ? 0 : 1);
      return c != 0 ? c : byLevel(a, b);
    },
  });
  return list;
}

/// Ordine dei tipi senza livello (quello della categoria Regole).
final List<String> _kinds = CompendiumCategory.rules.types;

/// Ordine dei gruppi (data.category) di oggetti e talenti.
const List<String> _groups = [...itemFilterCategories, ...featCategories];
