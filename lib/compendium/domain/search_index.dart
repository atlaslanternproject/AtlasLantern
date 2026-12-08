// COMPENDIO — ricerca (Questionario 9, 08/12/2026): sempre in italiano E inglese,
// per alias scritti a mano e per ID, tollerante agli errori di battitura.
// Indice in memoria: pochi millisecondi anche con migliaia di voci, offline.
// Ordine dei risultati: esatti, poi "inizia con", poi "contiene", poi con al
// massimo 1 errore (parole da 4 a 6 lettere) o 2 errori (7 lettere o più).
// Solo Dart puro.
import 'compendium_entry.dart';

/// Minuscole, senza accenti, apostrofi e trattini: "Palla-di-fuoco" = "palla di fuoco".
String normalize(String s) {
  const accents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'è': 'e', 'é': 'e', 'ê': 'e', 'ì': 'i', 'í': 'i',
    'î': 'i', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'ù': 'u', 'ú': 'u', 'û': 'u',
  };
  final buf = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    buf.write(accents[ch] ?? ch);
  }
  return buf.toString().replaceAll(RegExp(r"['’\-_./]"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

class SearchIndex {
  SearchIndex(Iterable<CompendiumEntry> entries) {
    for (final e in entries) {
      final keys = <String>{
        normalize(e.id),
        ...e.name.values.where((v) => v.isNotEmpty).map(normalize),
        ...e.aliases.values.expand((l) => l).map(normalize),
      };
      for (final k in keys) {
        _byKey.putIfAbsent(k, () => []).add(e);
      }
    }
  }

  final Map<String, List<CompendiumEntry>> _byKey = {};

  List<CompendiumEntry> search(String query, {int limit = 50}) {
    final q = normalize(query);
    if (q.isEmpty) return const [];
    final buckets = List.generate(4, (_) => <CompendiumEntry>{});
    final maxErrors = q.length >= 7 ? 2 : q.length >= 4 ? 1 : 0;
    for (final MapEntry(:key, :value) in _byKey.entries) {
      final int? rank;
      if (key == q) {
        rank = 0;
      } else if (key.startsWith(q) || key.split(' ').any((w) => w.startsWith(q))) {
        rank = 1;
      } else if (key.contains(q)) {
        rank = 2;
      } else if (maxErrors > 0 && _closeEnough(key, q, maxErrors)) {
        rank = 3;
      } else {
        rank = null;
      }
      if (rank != null) buckets[rank].addAll(value);
    }
    final seen = <String>{};
    return [
      for (final b in buckets)
        for (final e in b)
          if (seen.add(e.id)) e,
    ].take(limit).toList();
  }

  /// Vicino abbastanza: tutta la chiave, o una sua parola, entro [max] errori.
  static bool _closeEnough(String key, String q, int max) =>
      distance(key, q) <= max || key.split(' ').any((w) => distance(w, q) <= max);

  /// Distanza di modifica (Levenshtein); 99 se le lunghezze sono troppo diverse.
  static int distance(String a, String b) {
    if ((a.length - b.length).abs() > 2) return 99;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = <int>[i];
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final best = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost].reduce((x, y) => x < y ? x : y);
        cur.add(best);
      }
      prev = cur;
    }
    return prev[b.length];
  }
}
