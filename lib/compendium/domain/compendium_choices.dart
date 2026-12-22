// COMPENDIO — scelte di chi consulta (Q11-3, 08/12/2026).
// CompendiumChoices: vista (carte/elenco), ordinamento, scheda (Consigliati / Scelti da
//   me / Tutti), filtri e PREFERITI. Si salvano sul dispositivo e, con un accesso, nel
//   documento delle preferenze dell'account come UN solo campo "compendium" (le regole
//   attuali permettono 40 campi: ne usiamo 8, nessuna regola da cambiare).
// CompendiumHistory: solo sul dispositivo: aperti di recente, voci già viste (per il
//   pallino NEW, con la versione) e voci aperte (per i traguardi).
// Solo Dart puro.
import 'compendium_entry.dart';
import 'entry_filters.dart';
import 'entry_sort.dart';

enum CompendiumTab { recommended, mine, all }

/// Massimo di preferiti salvati (il documento dell'account resta piccolo).
const int maxFavorites = 500;

/// Quanti "aperti di recente" si ricordano.
const int maxRecent = 10;

class CompendiumChoices {
  const CompendiumChoices({
    this.grid = true,
    this.sort = EntrySort.level,
    this.tab = CompendiumTab.all,
    this.filters = const EntryFilters(),
    this.favorites = const {},
  });

  final bool grid;
  final EntrySort sort;
  final CompendiumTab tab;
  final EntryFilters filters;
  final Set<String> favorites;

  CompendiumChoices copyWith({
    bool? grid,
    EntrySort? sort,
    CompendiumTab? tab,
    EntryFilters? filters,
    Set<String>? favorites,
  }) => CompendiumChoices(
    grid: grid ?? this.grid,
    sort: sort ?? this.sort,
    tab: tab ?? this.tab,
    filters: filters ?? this.filters,
    favorites: favorites ?? this.favorites,
  );

  /// Aggiunge o toglie un preferito (oltre il massimo non ne aggiunge).
  CompendiumChoices toggleFavorite(String id) {
    if (favorites.contains(id)) return copyWith(favorites: {...favorites}..remove(id));
    if (favorites.length >= maxFavorites) return this;
    return copyWith(favorites: {...favorites, id});
  }

  Map<String, Object> toMap() => {
    'grid': grid,
    'sort': sort.name,
    'tab': tab.name,
    'filters': filters.toMap(),
    'favorites': favorites.toList()..sort(),
  };

  factory CompendiumChoices.fromMap(Map<String, dynamic>? m) {
    if (m == null) return const CompendiumChoices();
    final f = m['filters'];
    final fav = m['favorites'];
    return CompendiumChoices(
      grid: m['grid'] != false,
      sort: EntrySort.values.where((s) => s.name == m['sort']).firstOrNull ?? EntrySort.level,
      tab: CompendiumTab.values.where((t) => t.name == m['tab']).firstOrNull ?? CompendiumTab.all,
      filters: EntryFilters.fromMap(f is Map ? Map<String, dynamic>.from(f) : null),
      favorites: fav is List ? fav.whereType<String>().take(maxFavorites).toSet() : const {},
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CompendiumChoices &&
      other.grid == grid &&
      other.sort == sort &&
      other.tab == tab &&
      other.filters == filters &&
      other.favorites.length == favorites.length &&
      other.favorites.containsAll(favorites);

  @override
  int get hashCode => Object.hash(grid, sort, tab, filters, favorites.length);
}

class CompendiumHistory {
  const CompendiumHistory({this.recent = const [], this.seen = const {}, this.opened = const {}});

  /// Ultime voci aperte, la più recente per prima.
  final List<String> recent;

  /// Versione già vista di ogni voce. Vuoto = primo avvio (nessun NEW).
  final Map<String, int> seen;

  /// Voci aperte almeno una volta (traguardo "Topo di biblioteca").
  final Set<String> opened;

  /// NEW: voce aggiunta o cambiata da un pacchetto dopo il primo avvio, non ancora aperta.
  bool isNew(CompendiumEntry e) => seen.isNotEmpty && (seen[e.id] ?? 0) < e.version;

  /// Primo avvio: tutte le voci di adesso contano come già viste.
  CompendiumHistory baseline(Iterable<CompendiumEntry> all) => seen.isNotEmpty
      ? this
      : CompendiumHistory(recent: recent, opened: opened, seen: {for (final e in all) e.id: e.version});

  CompendiumHistory open(CompendiumEntry e) => CompendiumHistory(
    recent: [e.id, ...recent.where((id) => id != e.id)].take(maxRecent).toList(),
    seen: {...seen, e.id: e.version},
    opened: {...opened, e.id},
  );

  Map<String, Object> toMap() => {'recent': recent, 'seen': seen, 'opened': opened.toList()..sort()};

  factory CompendiumHistory.fromMap(Map<String, dynamic>? m) {
    if (m == null) return const CompendiumHistory();
    final r = m['recent'], s = m['seen'], o = m['opened'];
    return CompendiumHistory(
      recent: r is List ? r.whereType<String>().take(maxRecent).toList() : const [],
      seen: s is Map
          ? {
              for (final MapEntry(:key, :value) in s.entries)
                if (value is int) '$key': value,
            }
          : const {},
      opened: o is List ? o.whereType<String>().toSet() : const {},
    );
  }
}
