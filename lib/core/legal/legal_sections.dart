// Testo legale (informativa, termini) diviso in parti (08/12/2026): UNICA regola,
// usata dalla pagina pubblica /privacy (privacy_web_page.dart) e dalla pagina
// nell'app (legal_text_page.dart), così le due mostrano lo stesso testo allo stesso
// modo. Regole del testo nei file di traduzione:
// - prima riga = titolo (con la data dell'ultimo aggiornamento);
// - paragrafi separati da una riga vuota; un paragrafo che inizia con una riga breve
//   senza punto finale = titoletto della sezione;
// - righe che iniziano con "• " = elenco.

/// Una riga di testo: paragrafo o voce di elenco.
class LegalLine {
  const LegalLine(this.text, {this.bullet = false});
  final String text;
  final bool bullet;
}

/// Una sezione: titoletto facoltativo + righe.
class LegalSection {
  const LegalSection(this.heading, this.lines);
  final String? heading;
  final List<LegalLine> lines;
}

class LegalDoc {
  const LegalDoc(this.title, this.sections);
  final String title;
  final List<LegalSection> sections;
}

LegalDoc parseLegalText(String body) {
  final blocks = body.split('\n\n');
  var title = '';
  final sections = <LegalSection>[];
  for (var i = 0; i < blocks.length; i++) {
    final lines = blocks[i].split('\n');
    String? heading;
    if (i == 0) {
      title = lines.removeAt(0);
    } else if (lines.length > 1 && !lines.first.trimRight().endsWith('.')) {
      heading = lines.removeAt(0);
    }
    sections.add(LegalSection(heading, [
      for (final l in lines)
        l.startsWith('• ') ? LegalLine(l.substring(2), bullet: true) : LegalLine(l),
    ]));
  }
  return LegalDoc(title, sections);
}
