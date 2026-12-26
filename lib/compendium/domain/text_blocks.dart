// COMPENDIO — testo di una voce diviso in PARAGRAFI e TABELLE (24/12/2026), UNICO per la
// scheda (entry_text.dart), il controllo dei pacchetti (pack_validator.dart) e i test.
// Formato delle tabelle nelle sorgenti (righe che iniziano con "|"):
//   **Titolo**                      ← paragrafo in grassetto SOPRA la tabella (facoltativo)
//   | **Colonna 1** | **Colonna 2** |  ← intestazione (prima riga)
//   | --- | --- |                   ← separatore (seconda riga)
//   | valore | valore |             ← righe, tante celle quante l'intestazione
// Due tabelle diverse sono separate da una riga vuota. Il grassetto "**" nelle celle resta.
// Se una tabella "si rompe": guardare [tableProblems], che dice quale riga non torna.
// Solo Dart puro.

/// Un pezzo del testo: paragrafo ([TextParagraph]) o tabella ([TextTable]).
sealed class TextBlock {
  const TextBlock();
}

/// Testo normale (può contenere "\n" e "**grassetto**").
class TextParagraph extends TextBlock {
  const TextParagraph(this.text);
  final String text;
}

/// Tabella: intestazioni senza "**" e righe di celle (con il loro grassetto).
class TextTable extends TextBlock {
  const TextTable(this.header, this.rows);
  final List<String> header;
  final List<List<String>> rows;
}

/// Separatore "| --- | --- |" (anche con ":" per l'allineamento).
final RegExp _separator = RegExp(r'^\|(\s*:?-{3,}:?\s*\|)+$');

bool _isTableLine(String l) => l.trimLeft().startsWith('|');

/// Celle di una riga "| a | b |" → ["a", "b"].
List<String> tableCells(String line) {
  var l = line.trim();
  if (l.startsWith('|')) l = l.substring(1);
  if (l.endsWith('|')) l = l.substring(0, l.length - 1);
  return [for (final c in l.split('|')) c.trim()];
}

/// Gruppi di righe consecutive: (è tabella?, righe).
List<(bool, List<String>)> _groups(String text) {
  final out = <(bool, List<String>)>[];
  for (final line in text.split('\n')) {
    final isTable = _isTableLine(line);
    if (out.isEmpty || out.last.$1 != isTable) out.add((isTable, <String>[]));
    out.last.$2.add(line);
  }
  return out;
}

/// Divide il testo in paragrafi e tabelle. Le righe vuote ai bordi dei paragrafi si
/// tolgono (lo spazio lo mette la scheda). Una tabella senza separatore resta tabella:
/// la prima riga fa da intestazione (il controllo dei pacchetti la segnala).
List<TextBlock> parseTextBlocks(String text) {
  final blocks = <TextBlock>[];
  for (final (isTable, lines) in _groups(text)) {
    if (!isTable) {
      final t = lines.join('\n').replaceAll(RegExp(r'^\n+|\n+$'), '');
      if (t.trim().isNotEmpty) blocks.add(TextParagraph(t));
      continue;
    }
    final rows = [for (final l in lines) if (!_separator.hasMatch(l.trim())) tableCells(l)];
    final header = [for (final h in rows.first) h.replaceAll('**', '').trim()];
    blocks.add(TextTable(header, rows.skip(1).toList()));
  }
  return blocks;
}

/// Problemi di struttura delle tabelle (vuoto = tutto a posto): separatore mancante o
/// fuori posto, righe con un numero di celle diverso dall'intestazione.
List<String> tableProblems(String text) {
  final problems = <String>[];
  var n = 0;
  for (final (isTable, lines) in _groups(text)) {
    if (!isTable) continue;
    n++;
    final cols = tableCells(lines.first).length;
    if (lines.length < 2 || !_separator.hasMatch(lines[1].trim())) {
      problems.add('tabella $n: manca il separatore "| --- |" sotto l\'intestazione');
    }
    for (var i = 1; i < lines.length; i++) {
      final l = lines[i].trim();
      if (i > 1 && _separator.hasMatch(l)) problems.add('tabella $n, riga ${i + 1}: separatore in mezzo alle righe');
      final c = tableCells(l).length;
      if (c != cols) problems.add('tabella $n, riga ${i + 1}: $c celle invece di $cols ("${l.length > 40 ? '${l.substring(0, 40)}…' : l}")');
    }
  }
  return problems;
}
