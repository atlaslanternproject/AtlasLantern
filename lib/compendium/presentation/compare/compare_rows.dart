// COMPENDIO — CONFRONTO, righe della tabella (29/12/2026, Parte 8): unisce i dati delle due
// voci (righe "etichetta, valore" di entry_facts.dart) per etichetta, nell'ordine della prima
// voce e poi quelle che ha solo la seconda. Dart puro: si prova senza schermata.
// [differs] = i due valori non sono uguali (anche quando uno dei due manca).

class CompareRow {
  const CompareRow(this.label, this.left, this.right);

  final String label;
  final String? left;
  final String? right;

  bool get differs => left != right;
}

List<CompareRow> compareRows(List<(String, String)> left, List<(String, String)> right) {
  final l = {for (final (k, v) in left) k: v};
  final r = {for (final (k, v) in right) k: v};
  return [
    for (final k in {...l.keys, ...r.keys}) CompareRow(k, l[k], r[k]),
  ];
}
