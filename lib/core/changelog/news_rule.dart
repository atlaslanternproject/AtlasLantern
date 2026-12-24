// Novità di Lucien — QUALI mostrare (24/12/2026, decisione del proprietario). Regola pura:
// - una volta sola, e solo se fra l'ultima versione vista e quella installata c'è almeno
//   una versione con una funzione o un contenuto nuovo per chi usa l'app
//   (ChangelogEntry.lucien); correzioni e lavori interni restano solo nell'elenco Novità;
// - se sono state saltate più versioni: UN solo fumetto con le cose importanti = la prima
//   riga di ogni versione (la più importante, scritta per prima), dalla più nuova, al
//   massimo [maxMergedLines].
// Coperta da test/whats_new_test.dart. Solo Dart puro.
import 'changelog.dart';

/// Righe al massimo nel fumetto che riassume più versioni.
const int maxMergedLines = 6;

/// Confronta due versioni "0.88.1" (anche con "+build", che si ignora): <0, 0, >0.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v.split('+').first.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final c = (i < x.length ? x[i] : 0).compareTo(i < y.length ? y[i] : 0);
    if (c != 0) return c;
  }
  return 0;
}

/// Novità da presentare passando da [lastSeen] a [current]; null = nessun fumetto.
ChangelogEntry? newsToShow(List<ChangelogEntry> entries, {required String lastSeen, required String current}) {
  final pending = entries
      .where((e) => e.lucien && compareVersions(e.version, lastSeen) > 0 && compareVersions(e.version, current) <= 0)
      .toList()
    ..sort((a, b) => compareVersions(b.version, a.version));
  if (pending.isEmpty) return null;
  if (pending.length == 1) return pending.single;
  return ChangelogEntry(
    version: current,
    date: pending.first.date,
    lines: {
      for (final lang in ['it', 'en'])
        lang: [for (final e in pending) ...e.linesFor(lang).take(1)].take(maxMergedLines).toList(),
    },
  );
}
