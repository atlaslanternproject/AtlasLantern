// COMPENDIO — testo di una CLASSE (o sottoclasse) diviso in parti (mockup 28/12/2026,
// regola 8 di Yato: "scheda a linguette e righe chiuse, non un testo unico enorme").
// Il testo NON cambia: si cerca solo dove inizia ogni parte.
// - introduzione: tutto quello che viene prima del primo privilegio;
// - privilegi: un paragrafo in grassetto "Livello N: Nome" / "Level N: Name";
// - opzioni (Suppliche occulte del Warlock, Metamagia dello Stregone): dal paragrafo
//   "Opzioni di …" / "… Options"; ogni opzione inizia con il suo nome in grassetto
//   (non sono nomi le righe "Prerequisito…", "Costo…").
// Rimettendo insieme le parti si riottiene il testo identico (c'è un test).
// Se una classe nuova ha titoli scritti in un altro modo: cambiare le espressioni qui sotto.
// Solo Dart puro.

/// Una parte del testo: titolo (senza asterischi), livello se è un privilegio,
/// inizio e fine nel testo originale (il titolo è compreso).
class TextSection {
  const TextSection({required this.key, required this.title, required this.start, required this.end, this.level});

  /// Chiave stabile tra le lingue: 'feature-0', 'feature-1'…, 'option-0'…
  final String key;
  final String title;
  final int? level;
  final int start;
  final int end;

  /// Testo della parte SENZA la riga del titolo.
  String bodyOf(String text) {
    final s = text.substring(start, end);
    final cut = s.indexOf('\n\n');
    return cut < 0 ? '' : s.substring(cut).trim();
  }
}

class ClassText {
  const ClassText({required this.text, required this.introEnd, required this.features, this.optionsHeading, required this.options});

  final String text;

  /// Fine dell'introduzione (prima del primo privilegio).
  final int introEnd;
  final List<TextSection> features;

  /// Titolo della parte delle opzioni ("Opzioni di suppliche occulte"), null se non c'è.
  final TextSection? optionsHeading;
  final List<TextSection> options;

  String get intro => text.substring(0, introEnd).trim();

  /// Testo prima della prima opzione (riga "elencate in ordine alfabetico").
  String get optionsIntro => optionsHeading == null ? '' : optionsHeading!.bodyOf(text);

  /// Tutte le parti in ordine (privilegi, titolo delle opzioni, opzioni).
  List<TextSection> get sections => [...features, ?optionsHeading, ...options];

  /// Parte che contiene la posizione [offset] del testo (null = introduzione).
  TextSection? sectionAt(int offset) {
    TextSection? found;
    for (final s in sections) {
      if (s.start <= offset) found = s;
    }
    return found;
  }
}

/// Paragrafo del privilegio [name] di livello [level] (30/12/2026, linguetta Privilegi): stesso nome,
/// anche se i dati aggiungono "(un utilizzo)"; meglio se dello stesso livello (i privilegi che tornano
/// hanno un paragrafo solo). Se il nome non c'è, l'unico paragrafo di quel livello; altrimenti null.
TextSection? featureSection(ClassText text, String name, int level) {
  final plain = name.replaceFirst(RegExp(r' \([^)]*\)$'), '').toLowerCase();
  final same = [for (final s in text.features) if (s.title.toLowerCase() == plain || s.title.toLowerCase() == name.toLowerCase()) s];
  final here = [for (final s in text.features) if (s.level == level) s];
  return same.where((s) => s.level == level).firstOrNull ?? same.firstOrNull ?? (here.length == 1 ? here.single : null);
}

final RegExp _boldParagraph = RegExp(r'(?:^|\n\n)\*\*([^*\n]+)\*\*(?=\n\n|$)');
final RegExp _feature = RegExp(r'^(?:Livello|Level) (\d+): (.+)$');
final RegExp _optionsTitle = RegExp(r'^(?:Opzioni d.+|.+ Options)$');
final RegExp _notAName = RegExp(r'^(?:Prerequisit|Costo|Cost)');

ClassText splitClassText(String text) {
  final features = <TextSection>[];
  final options = <TextSection>[];
  TextSection? heading;
  // Inizi: (posizione, titolo, livello, tipo 0=privilegio 1=titolo opzioni 2=opzione).
  final starts = <(int, String, int?, int)>[];
  for (final m in _boldParagraph.allMatches(text)) {
    final title = m.group(1)!.trim();
    final at = m.start == 0 ? 0 : m.start + 2;
    final f = _feature.firstMatch(title);
    final inOptions = starts.any((s) => s.$4 >= 1);
    if (!inOptions && f != null) {
      starts.add((at, f.group(2)!.trim(), int.parse(f.group(1)!), 0));
    } else if (!inOptions && starts.isNotEmpty && _optionsTitle.hasMatch(title)) {
      starts.add((at, title, null, 1));
    } else if (inOptions && !_notAName.hasMatch(title)) {
      starts.add((at, title, null, 2));
    }
  }
  for (var i = 0; i < starts.length; i++) {
    final (at, title, level, kind) = starts[i];
    final end = i + 1 < starts.length ? starts[i + 1].$1 : text.length;
    final key = kind == 0 ? 'feature-${features.length}' : kind == 1 ? 'options' : 'option-${options.length}';
    final s = TextSection(key: key, title: title, level: level, start: at, end: end);
    switch (kind) {
      case 0:
        features.add(s);
      case 1:
        heading = s;
      default:
        options.add(s);
    }
  }
  return ClassText(
    text: text,
    introEnd: starts.isEmpty ? text.length : starts.first.$1,
    features: features,
    optionsHeading: heading,
    options: options,
  );
}
