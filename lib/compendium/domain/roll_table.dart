// COMPENDIO — tabelle da TIRARE (29/12/2026): una voce con data.roll ('d100') ha nel testo una
// tabella la cui prima colonna è il risultato del dado ("1", "2"… oppure "4-5"). UNICO posto che
// trova la riga di un risultato, per il pulsante Tira (equipment/roll_table_section.dart), il
// controllo dei pacchetti e i test. Oggi: Monili (EQT007). Solo Dart puro.
// Se un risultato non trova la riga: guardare [rollTableProblems].
import 'compendium_entry.dart';
import 'text_blocks.dart';

/// Facce del dado di una tabella da tirare ('d100' → 100); null se la voce non si tira.
int? rollTableFaces(CompendiumEntry e) => switch (e.data['roll']) {
      final String r when RegExp(r'^d\d+$').hasMatch(r) => int.parse(r.substring(1)),
      _ => null,
    };

/// Intervallo della prima cella: "7" → (7, 7), "4-5" o "4–5" → (4, 5); "00" vale 100.
(int, int)? _range(String cell) {
  final parts = cell.replaceAll('**', '').split(RegExp(r'\s*[-–]\s*'));
  final nums = [for (final p in parts) int.tryParse(p.trim())];
  if (nums.isEmpty || nums.length > 2 || nums.contains(null)) return null;
  int fix(int n) => n == 0 ? 100 : n;
  return (fix(nums.first!), fix(nums.last!));
}

/// Prima tabella del testo con la prima colonna di numeri.
TextTable? _table(String text) {
  for (final b in parseTextBlocks(text)) {
    if (b is TextTable && b.rows.isNotEmpty && b.rows.every((r) => _range(r.first) != null)) return b;
  }
  return null;
}

/// Celle della riga per il risultato [roll] (senza la prima colonna); null se non c'è.
List<String>? rollTableRow(String text, int roll) {
  final t = _table(text);
  if (t == null) return null;
  for (final r in t.rows) {
    final (a, b) = _range(r.first)!;
    if (roll >= a && roll <= b) return r.skip(1).toList();
  }
  return null;
}

/// Problemi (vuoto = a posto): ogni risultato da 1 alle facce del dado ha una e una sola riga.
List<String> rollTableProblems(String text, int faces) {
  final t = _table(text);
  if (t == null) return ['tabella da tirare: nessuna tabella con la prima colonna di numeri'];
  final problems = <String>[];
  for (var n = 1; n <= faces; n++) {
    final hits = t.rows.where((r) {
      final (a, b) = _range(r.first)!;
      return n >= a && n <= b;
    }).length;
    if (hits != 1) problems.add('tabella da tirare: il risultato $n ha $hits righe');
  }
  return problems;
}
