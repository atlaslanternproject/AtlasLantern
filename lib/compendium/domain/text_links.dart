// COMPENDIO — NOMI CHE SI TOCCANO nei testi (29/12/2026, Parte 7). Modulo UNICO usato sia
// dallo strumento che riempie i `links` (tool/fill_links.dart) sia dalla schermata
// (presentation/entry_text.dart), così trovano gli stessi nomi. Regole (prompt_pezzi, punto 5):
// - solo i codici in `links` della voce (mai cercare in tutto il compendio: lo fa solo lo strumento);
// - parole intere, nome più lungo per primo, maiuscole e minuscole uguali;
// - condizioni: singolare, plurale e femminile ("avvelenato/a/i/e");
// - un solo collegamento per voce in ogni paragrafo; niente collegamenti verso la voce stessa.
// - 30/12/2026: ordine FISSO a parità di lunghezza (prima il tipo, [linkRank], poi il codice): prima
//   dipendeva dal motore (browser e strumento sceglievano voci diverse tra due omonimi).
// Solo Dart puro. Se un nome non si collega: guardare [linkForms] e [_isWordChar].
class LinkTarget {
  const LinkTarget(this.id, this.names, {this.type});

  final String id;

  /// Tipo della voce (spell, rule…): sceglie tra due voci con lo stesso nome ([linkRank]).
  final String? type;

  /// Nomi da cercare (nome, alias, forme): già nella lingua del testo.
  final List<String> names;
}

/// Pezzo di testo: [id] = voce da aprire, null = testo normale.
class LinkPiece {
  const LinkPiece(this.text, [this.id]);

  final String text;
  final String? id;
}

/// Forme di un nome: per le condizioni (tipo "condition") anche femminile e plurale della prima
/// parola ("Privo di sensi" → priva/privi/prive di sensi).
List<String> linkForms(String name, {bool condition = false}) {
  final n = name.trim();
  if (n.isEmpty) return const [];
  if (!condition) return [n];
  final sp = n.indexOf(' ');
  final first = sp < 0 ? n : n.substring(0, sp);
  final rest = sp < 0 ? '' : n.substring(sp);
  final stem = first.substring(0, first.length - 1);
  final last = first[first.length - 1].toLowerCase();
  final ends = switch (last) { 'o' => ['o', 'a', 'i', 'e'], 'e' => ['e', 'i'], _ => [last] };
  return {n, for (final e in ends) '$stem$e$rest'}.toList();
}

/// Precedenza tra voci con lo stesso nome (30/12/2026): "scurovisione" porta alla regola e non
/// all'incantesimo, "indebolimento" alla condizione; tra creatura e oggetto (cavalcature) vince
/// l'oggetto nelle voci dell'equipaggiamento (prezzi), altrove la creatura. Più basso = prima.
const List<String> _typeOrder = ['condition', 'rule', 'spell', 'monster', 'feat', 'item', 'weapon', 'armor', 'tool'];

const Set<String> _equipment = {'item', 'weapon', 'armor', 'tool', 'equipment_table'};

int linkRank(String? fromType, String? toType) {
  if (toType == 'item' && _equipment.contains(fromType)) return -1;
  final i = _typeOrder.indexOf(toType ?? '');
  return i < 0 ? _typeOrder.length : i;
}

bool _isWordChar(int c) =>
    (c >= 0x30 && c <= 0x39) || (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || c >= 0xC0 && c != 0xD7 && c != 0xF7 && c < 0x2000;

/// Divide [text] in pezzi con i nomi di [targets] (tranne [selfId]). [used] = voci già collegate
/// nello stesso paragrafo (si passa lo stesso insieme a tutti i pezzi di un paragrafo).
/// [fromType] = tipo della voce che si legge (per la scelta tra omonimi).
List<LinkPiece> linkify(String text, List<LinkTarget> targets, {String? selfId, Set<String>? used, String? fromType}) {
  final forms = <(String, String, int)>[
    for (final t in targets)
      if (t.id != selfId)
        for (final n in t.names)
          if (n.trim().length >= 3) (n.toLowerCase(), t.id, linkRank(fromType, t.type)),
  ]..sort((a, b) {
      // Più lungo prima; a parità: tipo, codice, nome (ordine uguale su ogni motore).
      final byLength = b.$1.length.compareTo(a.$1.length);
      if (byLength != 0) return byLength;
      if (a.$3 != b.$3) return a.$3.compareTo(b.$3);
      final byId = a.$2.compareTo(b.$2);
      return byId != 0 ? byId : a.$1.compareTo(b.$1);
    });
  if (forms.isEmpty) return [LinkPiece(text)];
  final low = text.toLowerCase();
  used ??= <String>{};
  final out = <LinkPiece>[];
  var start = 0;
  var i = 0;
  while (i < text.length) {
    if (i > 0 && _isWordChar(low.codeUnitAt(i - 1))) {
      i++;
      continue;
    }
    (String, String, int)? hit;
    for (final f in forms) {
      if (used.contains(f.$2) || !low.startsWith(f.$1, i)) continue;
      final end = i + f.$1.length;
      if (end < low.length && _isWordChar(low.codeUnitAt(end))) continue;
      hit = f;
      break;
    }
    if (hit == null) {
      i++;
      continue;
    }
    if (i > start) out.add(LinkPiece(text.substring(start, i)));
    out.add(LinkPiece(text.substring(i, i + hit.$1.length), hit.$2));
    used.add(hit.$2);
    i += hit.$1.length;
    start = i;
  }
  if (start < text.length) out.add(LinkPiece(text.substring(start)));
  return out;
}

/// Codici di [targets] nominati in [text] (lo strumento che riempie i `links`).
Set<String> linkedIds(String text, List<LinkTarget> targets, {String? selfId, String? fromType}) =>
    {for (final p in linkify(text, targets, selfId: selfId, fromType: fromType)) if (p.id != null) p.id!};
