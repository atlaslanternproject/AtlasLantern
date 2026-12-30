// COMPENDIO — controllo del "100%" (29/12/2026, Parte 9): per ogni voce le sei condizioni del
// prompt "Compendio al 100%": 1 testo italiano, 2 dati nei campi, 3 icona vera (mai la riserva),
// 4 collegamenti alle voci che nomina, 5 si trova (ricerca e filtri), 6 approvata.
// Dart puro: lo usano la pagina "Cosa manca" (Modalità sviluppatore) e il test che ferma la
// perdita di testo, dati, icona o collegamenti. L'icona la controlla chi chiama ([hasIcon]):
// l'app guarda gli asset e le immagini private, il test i file.
// Capitoli = riquadri della Biblioteca, più sottoclassi e dati di tiro ("Tira dalla carta").
// Regole senza testo inglese: contate a parte, non bloccano il 100% (l'app è in italiano).
import 'compendium_category.dart';
import 'compendium_entry.dart';
import 'link_words.dart';

enum Need { text, data, icon, links, search, approved }

/// Schede fatte solo di dati (la scheda È il testo): niente paragrafo da controllare.
/// Dati di tiro: si aprono dall'incantesimo. Se un tipo nuovo è così: aggiungerlo qui.
const Set<String> dataOnlyTypes = {'armor', 'weapon', 'monster', 'spell_action'};

/// Termini del glossario: una definizione, niente numeri; il testo può essere quello della
/// voce richiamata (data.ref).
const Set<String> termTypes = {'glossary'};

/// Campi che non sono "dati" (servono all'icona o ai collegamenti).
const Set<String> _notData = {'icon', 'links'};

class EntryGap {
  const EntryGap(this.entry, this.missing);

  final CompendiumEntry entry;
  final Set<Need> missing;
}

class ChapterReport {
  const ChapterReport(this.chapter, this.total, this.gaps);

  /// Nome della categoria della Biblioteca, oppure 'subclasses' / 'spellRolls'.
  final String chapter;
  final int total;

  /// Solo le voci a cui manca qualcosa.
  final List<EntryGap> gaps;

  int get complete => total - gaps.length;
  int missing(Need n) => gaps.where((g) => g.missing.contains(n)).length;
}

class CompletenessReport {
  const CompletenessReport(this.chapters, this.rulesWithoutEnglish);

  final List<ChapterReport> chapters;

  /// Regole (REG) senza testo inglese: a parte, non bloccano il 100%.
  final List<String> rulesWithoutEnglish;
}

/// Capitolo di una voce.
String chapterOf(CompendiumEntry e) => switch (e.type) {
      'subclass' => 'subclasses',
      'spell_action' => 'spellRolls',
      _ => CompendiumCategory.of(e)?.name ?? 'other',
    };

/// Codici che il testo di ogni voce nomina, con lo stesso calcolo dello strumento dei `links`.
Map<String, Set<String>> expectedLinksOf(List<CompendiumEntry> all) => expectedLinks<CompendiumEntry>(
      all,
      id: (e) => e.id,
      type: (e) => e.type,
      names: (e, l) => [?e.name[l], ...?e.aliases[l]],
      text: (e, l) => [?e.text[l], ?e.higherLevels[l]].join('\n'),
    );

/// Condizioni che mancano a [e] ([expected] = codici che il suo testo nomina).
/// [refText] = la voce richiamata da un termine del glossario ha il testo italiano.
Set<Need> missingOf(CompendiumEntry e, {required bool icon, required Set<String> expected, bool refText = false}) {
  final roll = e.type == 'spell_action'; // dati di tiro: niente testo, si aprono dall'incantesimo
  final term = termTypes.contains(e.type);
  return {
    if (!dataOnlyTypes.contains(e.type) && (e.text['it'] ?? '').trim().isEmpty && !(term && refText)) Need.text,
    if (!term && !e.data.keys.any((k) => !_notData.contains(k))) Need.data,
    if (!icon) Need.icon,
    if (!expected.every(e.links.contains)) Need.links,
    if ((e.name['it'] ?? '').trim().isEmpty || (!roll && chapterOf(e) == 'other')) Need.search,
    if (!e.isApproved) Need.approved,
  };
}

/// Il controllo di tutte le voci [all] (quelle che chi guarda può vedere).
CompletenessReport checkCompleteness(List<CompendiumEntry> all, {required bool Function(CompendiumEntry) hasIcon}) {
  // Una voce pubblica collega solo voci pubbliche (il pacchetto pubblico non conosce le private):
  // i suoi collegamenti attesi si calcolano senza le private.
  final private = expectedLinksOf(all);
  final public = expectedLinksOf([for (final e in all) if (e.source != EntrySource.privato) e]);
  // 30/12/2026: un collegamento verso una voce con lo stesso nome conta come fatto.
  final homonyms = linkHomonyms<CompendiumEntry>(all, id: (e) => e.id, type: (e) => e.type, names: (e, l) => [?e.name[l], ...?e.aliases[l]]);
  Set<String> expectedFor(CompendiumEntry e) => {
        for (final x in (e.source == EntrySource.privato ? private : public)[e.id] ?? const <String>{})
          if (e.links.contains(x) || !(homonyms[x]?.any(e.links.contains) ?? false)) x,
      };
  final byId = {for (final e in all) e.id: e};
  bool hasText(Object? id) => (byId[id]?.text['it'] ?? '').trim().isNotEmpty;
  final byChapter = <String, List<CompendiumEntry>>{};
  for (final e in all) {
    (byChapter[chapterOf(e)] ??= []).add(e);
  }
  final order = [...CompendiumCategory.values.map((c) => c.name), 'subclasses', 'spellRolls', 'other'];
  return CompletenessReport(
    [
      for (final c in order)
        if (byChapter[c] case final list?)
          ChapterReport(c, list.length, [
            for (final e in list..sort((a, b) => a.id.compareTo(b.id)))
              if (missingOf(e, icon: hasIcon(e), expected: expectedFor(e), refText: hasText(e.data['ref']))
                  case final m when m.isNotEmpty)
                EntryGap(e, m),
          ]),
    ],
    [
      for (final e in all)
        if (e.type == 'rule' && (e.text['en'] ?? '').trim().isEmpty) e.id,
    ]..sort(),
  );
}
