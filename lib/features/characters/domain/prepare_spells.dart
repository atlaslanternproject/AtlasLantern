// PERSONAGGI — cambiare gli incantesimi preparati dalla scheda (31/12/2026, disegno "prepara"): fra
// quali si sceglie, quanti se ne preparano e quando la classe lo permette. L'app lo ricorda ma non
// blocca: oltre il massimo o fuori momento si salva lo stesso, decide il DM.
// - Con il libro (REG069) si sceglie nel libro, altrimenti nelle liste della classe (REG067).
// - Quelli sempre preparati (sottoclasse, specie, suppliche) non contano e non sono in elenco.
// - Un preparato non più visibile in Biblioteca resta com'è.
// Quando si cambia (SRD 5.2.1, "Changing Your Prepared Spells" di ogni classe): salendo di livello,
// uno (Bardo, Stregone, Warlock); dopo un riposo lungo, uno (Paladino, Ranger) o quanti si vuole
// (Chierico, Druido, Mago). Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import '../../creation/domain/creation_catalog.dart';
import 'character.dart';
import 'class_spell_lists.dart';
import 'sheet/sheet_spells.dart';

enum PrepareWhen { levelUp, restOne, restAny }

class PrepareView {
  const PrepareView({required this.options, required this.max, required this.when, required this.book});

  /// In ordine di livello.
  final List<CompendiumEntry> options;
  final int max;
  final PrepareWhen when;

  /// Si sceglie nel libro degli incantesimi.
  final bool book;
}

/// null = nessuna classe con incantesimi, o la classe non è visibile in Biblioteca.
PrepareView? prepareView(CharacterBase base, CreationCatalog c) {
  final b = base.build, pick = b.classes.firstOrNull;
  final data = pick == null ? null : c.classData(pick.id), cls = c.entry(pick?.id, 'class');
  final magic = data?.spellcasting;
  if (pick == null || data == null || cls == null || magic == null) return null;
  final level = pick.level.clamp(1, 20), book = magic.spellbook != null;
  final always = {for (final s in sheetSpells(base, c).of(SpellState.always)) s.id};
  final found = <String, CompendiumEntry>{};
  void add(CompendiumEntry? e) {
    if (e != null && (!always.contains(e.id) || b.spells.prepared.contains(e.id))) found[e.id] = e;
  }

  for (final id in [...b.spells.prepared, if (book) ...b.spells.book]) {
    add(c.entry(id, 'spell'));
  }
  if (!book) {
    for (final list in spellListsOf(data, cls, level, cantrips: false)) {
      for (var l = 1; l <= highestSpellLevel(data, level); l++) {
        c.spells(l, list: list).map((id) => c.entry(id, 'spell')).forEach(add);
      }
    }
  }
  final options = found.values.toList()..sort((x, y) => CreationCatalog.spellLevel(x).compareTo(CreationCatalog.spellLevel(y)));
  return PrepareView(
    options: options,
    max: preparedSpells(data, level),
    when: magic.swapOnLevel.contains('prepared')
        ? PrepareWhen.levelUp
        : magic.kind == CasterKind.half
            ? PrepareWhen.restOne
            : PrepareWhen.restAny,
    book: book,
  );
}

/// Il personaggio con i preparati [chosen]; restano quelli che non erano in elenco.
Character prepareSpells(Character c, PrepareView v, Set<String> chosen) {
  final s = c.base.build.spells, listed = {for (final e in v.options) e.id};
  return c.copyWith(
    base: c.base.copyWith(
      build: c.base.build.copyWith(
        spells: SpellPicks(
          cantrips: s.cantrips,
          prepared: [
            for (final id in s.prepared) if (!listed.contains(id) || chosen.contains(id)) id,
            for (final e in v.options) if (chosen.contains(e.id) && !s.prepared.contains(e.id)) e.id,
          ],
          book: s.book,
        ),
      ),
    ),
  );
}
