// CREAZIONE GUIDATA — passo 7 INCANTESIMI: quanti trucchetti e incantesimi preparati al livello
// di partenza (REG067), il libro del Mago (REG069, i preparati si scelgono dal libro) e quali
// incantesimi si possono scegliere: quelli visibili in Biblioteca (anche privati) con la lista
// della classe in data.classes (classSpellListCode: "class.wizard" → "wizard").
// Solo Dart puro. Se mancano incantesimi di una classe: controllare data.classes delle voci.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_draft.dart';
import 'creation_options.dart';

/// Livello di partenza della creazione guidata (scelta di Yato: sempre dal 1°).
const int creationLevel = 1;

/// Cosa si sceglie: quanti (0 = niente) e fra quali voci, in ordine di nome.
typedef SpellChoices = ({
  int cantrips,
  int prepared,
  int book,
  List<CompendiumEntry> cantripList,
  List<CompendiumEntry> spellList,
});

/// Scelte di incantesimi della classe [cls] al livello di partenza.
SpellChoices spellChoices(CompendiumEntry cls, Iterable<CompendiumEntry> visible, String lang) {
  final c = ClassData.fromData(cls.data);
  if (c == null || c.spellcasting == null) {
    return (cantrips: 0, prepared: 0, book: 0, cantripList: const [], spellList: const []);
  }
  final list = classSpellListCode(cls.slug);
  final top = highestSpellLevel(c, creationLevel);
  bool inList(CompendiumEntry e) => ((e.data['classes'] as List?) ?? const []).contains(list);
  int level(CompendiumEntry e) => (e.data['level'] as num? ?? -1).toInt();
  final spells = [for (final e in creationEntries(visible, 'spell', lang)) if (inList(e)) e];
  return (
    cantrips: cantripsKnown(c, creationLevel),
    prepared: preparedSpells(c, creationLevel),
    book: spellbookSpells(list, creationLevel),
    cantripList: [for (final e in spells) if (level(e) == 0) e],
    spellList: [for (final e in spells) if (level(e) >= 1 && level(e) <= top) e],
  );
}

/// Passo completo: tutti i trucchetti e i preparati scelti fra quelli ammessi; con il libro,
/// il libro pieno e i preparati presi dal libro. Una classe senza incantesimi è già completa.
bool spellsDone(CreationDraft d, CompendiumEntry cls, Iterable<CompendiumEntry> visible) {
  final ch = spellChoices(cls, visible, 'en');
  final cantripIds = {for (final e in ch.cantripList) e.id};
  final spellIds = {for (final e in ch.spellList) e.id};
  bool exactly(List<String> picks, int n, Set<String> from) =>
      picks.length == n && picks.toSet().length == n && from.containsAll(picks);
  if (!exactly(d.cantrips, ch.cantrips, cantripIds)) return false;
  if (ch.book > 0) {
    return exactly(d.book, ch.book, spellIds) && exactly(d.prepared, ch.prepared, d.book.toSet());
  }
  return exactly(d.prepared, ch.prepared, spellIds);
}

/// Aggiunge o toglie [id] da [picks], senza superare [max].
List<String> toggleSpell(List<String> picks, String id, int max) => picks.contains(id)
    ? [for (final x in picks) if (x != id) x]
    : (picks.length < max ? [...picks, id] : picks);
