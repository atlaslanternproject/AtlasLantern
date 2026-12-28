// RICERCA OVUNQUE — ricerche recenti (mockup 28/12/2026). Salvate SOLO su questo
// dispositivo (SharedPreferences), mai sull'account né su Firebase; si cancellano con
// "Cancella" nella pagina della ricerca. Al massimo [recentSearchMax], la più nuova prima,
// senza doppioni (stessa parola scritta in modo diverso = una sola).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../compendium/domain/search_index.dart' show normalize;

/// Quante ricerche recenti si tengono (se sono troppe: cambiare qui).
const int recentSearchMax = 8;

/// Chiave nella memoria del dispositivo.
const String recentSearchKey = 'search.recent';

class RecentSearches extends Notifier<List<String>> {
  @override
  List<String> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final saved = (await SharedPreferences.getInstance()).getStringList(recentSearchKey) ?? const [];
    if (state.isEmpty) state = saved;
  }

  /// Aggiunge [query] in cima (parole di meno di 2 lettere: niente).
  Future<void> add(String query) async {
    final q = query.trim();
    if (q.length < 2) return;
    state = [q, ...state.where((s) => normalize(s) != normalize(q))].take(recentSearchMax).toList();
    await (await SharedPreferences.getInstance()).setStringList(recentSearchKey, state);
  }

  Future<void> clear() async {
    state = const [];
    await (await SharedPreferences.getInstance()).remove(recentSearchKey);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);
