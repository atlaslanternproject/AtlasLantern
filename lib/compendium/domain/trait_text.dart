// COMPENDIO — il paragrafo di UN tratto dentro il testo di una specie (30/12/2026): nei testi ogni
// tratto inizia con il suo nome in grassetto e il punto ("**Scurovisione.** …") e finisce dove
// inizia il successivo. Il testo NON cambia: si ritaglia solo. Solo Dart puro.

final RegExp _traitStart = RegExp(r'(?:^|\n\n)\*\*([^*\n]+)\.\*\* ?');

/// Testo del tratto [name] senza il suo nome; '' se il testo non ha un paragrafo con quel nome.
String traitText(String text, String name) {
  final starts = _traitStart.allMatches(text).toList();
  for (final (i, m) in starts.indexed) {
    if (m.group(1)!.trim().toLowerCase() != name.trim().toLowerCase()) continue;
    return text.substring(m.end, i + 1 < starts.length ? starts[i + 1].start : text.length).trim();
  }
  return '';
}
