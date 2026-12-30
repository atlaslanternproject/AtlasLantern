// COMPENDIO — ricerca DENTRO i testi delle voci (mockup 28/12/2026, "Anche nel testo").
// - Si prepara al primo uso (provider pigro), mai all'avvio: non rallenta l'app.
// - Stessa regola dei nomi (search_index.dart): minuscole, senza accenti e apostrofi.
// - Per ogni voce la prima frase trovata, con la parola da evidenziare; per classi e
//   sottoclassi una per ogni parte (privilegio o supplica: class_text.dart), con il titolo.
// - Collegamenti [[CND012]] mostrati con il nome della voce, senza asterischi.
// Tutto in memoria: funziona senza rete. Solo Dart puro.
import 'class_text.dart';
import 'compendium_entry.dart';
import 'search_index.dart' show normalize;

/// Parole più corte di così non si cercano nei testi (troppi risultati).
const int textSearchMinLength = 3;

/// Lettere mostrate prima e dopo la parola trovata (se la frase è troppo lunga: cambiare qui).
const int _around = 48;

class TextHit {
  const TextHit({required this.entry, required this.before, required this.match, required this.after, this.section});

  final CompendiumEntry entry;

  /// Parte della classe in cui compare (privilegio o supplica), null per le altre voci.
  final TextSection? section;
  final String before;
  final String match;
  final String after;
}

class TextSearchIndex {
  TextSearchIndex(Iterable<CompendiumEntry> entries, this.lang, {this.nameOf}) {
    for (final e in entries) {
      final t = e.textIn(lang) ?? e.textIn('en');
      if (t == null) continue;
      _docs.add((e, t, _fold(t), e.type == 'class' || e.type == 'subclass' ? splitClassText(t) : null));
    }
  }

  final String lang;
  /// Nomi delle voci collegate ([[CND012]] → "Avvelenato").
  final String? Function(String id)? nameOf;
  final List<(CompendiumEntry, String, String, ClassText?)> _docs = [];

  List<TextHit> search(String query, {int limit = 80}) {
    final q = normalize(query);
    if (q.length < textSearchMinLength) return const [];
    final hits = <TextHit>[];
    for (final (e, text, folded, parts) in _docs) {
      var from = 0;
      final seen = <String?>{};
      while (hits.length < limit) {
        final i = folded.indexOf(q, from);
        if (i < 0) break;
        final section = parts?.sectionAt(i);
        if (seen.add(section?.key)) hits.add(_hit(e, text, i, q.length, section));
        if (parts == null) break; // le altre voci: solo la prima frase
        from = section == null ? i + q.length : section.end;
      }
    }
    return hits;
  }

  TextHit _hit(CompendiumEntry e, String text, int i, int n, TextSection? section) {
    var a = (i - _around).clamp(0, text.length);
    var b = (i + n + _around).clamp(0, text.length);
    // Si taglia tra due parole.
    final first = a > 0 ? text.indexOf(' ', a) : -1;
    if (first >= 0 && first < i) a = first + 1;
    final last = b < text.length ? text.lastIndexOf(' ', b) : -1;
    if (last > i + n) b = last;
    return TextHit(
      entry: e,
      section: section,
      before: '${a > 0 ? '…' : ''}${_clean(text.substring(a, i))}',
      match: _clean(text.substring(i, i + n)),
      after: '${_clean(text.substring(i + n, b))}${b < text.length ? '…' : ''}',
    );
  }

  /// Testo da mostrare: senza asterischi e barre delle tabelle, collegamenti con il nome.
  String _clean(String s) => s
      .replaceAllMapped(RegExp(r'\[\[([A-Z]{3}\d{3})\]\]'), (m) => nameOf?.call(m.group(1)!) ?? m.group(1)!)
      .replaceAll('**', '')
      .replaceAll('|', ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// Come normalize (search_index.dart) ma lettera per lettera, SENZA cambiare la lunghezza:
/// così la posizione trovata vale anche nel testo originale.
String _fold(String s) {
  const accents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'è': 'e', 'é': 'e', 'ê': 'e', 'ì': 'i', 'í': 'i',
    'î': 'i', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'ù': 'u', 'ú': 'u', 'û': 'u',
  };
  const spaces = "'’-_./\n\r\t";
  final buf = StringBuffer();
  for (final unit in s.codeUnits) {
    final ch = String.fromCharCode(unit);
    final low = ch.toLowerCase();
    final one = low.length == 1 ? low : ch;
    buf.write(accents[one] ?? (spaces.contains(one) ? ' ' : one));
  }
  return buf.toString();
}
