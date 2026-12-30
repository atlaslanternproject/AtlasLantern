// PERSONAGGI — "Aggiungi al personaggio" dalla Biblioteca (31/12/2026): dove può andare una voce, che
// cosa avvisare e il personaggio dopo l'aggiunta. Vale per gli incantesimi e per i talenti che non
// chiedono scelte (quelli con scelte si prendono salendo di livello). L'app AVVISA soltanto: fuori
// lista, oltre il numero o di livello troppo alto si può aggiungere lo stesso, decide il DM.
// Numeri: REG067 (trucchetti, preparati, livello massimo) e REG069 (libro). Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import '../../creation/domain/creation_catalog.dart';
import '../../creation/domain/creation_draft.dart';
import '../../creation/domain/creation_feat_choices.dart';
import '../../creation/domain/creation_options.dart';
import '../../creation/domain/creation_steps.dart';
import 'character.dart';
import 'character_scores.dart';
import 'character_validation.dart';
import 'class_spell_lists.dart';
import 'sheet/sheet_build.dart';
import 'sheet/sheet_spells.dart';

enum AddPlace { cantrips, prepared, book, feat }

/// Un avviso: [code] (noClass, noMagic, offList, tooHigh, over, notInBook, prerequisite) e i numeri.
typedef AddWarning = ({String code, int n, int max});

final CreationCatalog _empty = CreationCatalog(const []);

/// La voce si può aggiungere a un personaggio? Se no il pulsante non compare.
bool canAddToCharacter(CompendiumEntry e) => switch (e.type) {
      'spell' => CreationCatalog.spellLevel(e) >= 0,
      'feat' => creationUnusable(e).isEmpty &&
          AbilityIncrease.fromData(e.data['abilityIncrease']) == null &&
          featChoices(e, '', CreationStep.classe, const CreationDraft(), _empty).isEmpty,
      _ => false,
    };

/// Dove può andare, la prima è quella proposta.
List<AddPlace> addPlaces(CharacterBase base, CompendiumEntry e, CreationCatalog c) {
  if (e.type == 'feat') return const [AddPlace.feat];
  if (CreationCatalog.spellLevel(e) == 0) return const [AddPlace.cantrips];
  return sheetSpells(base, c).hasBook ? const [AddPlace.book, AddPlace.prepared] : const [AddPlace.prepared];
}

/// C'è già, lì (o in un modo che lo rende inutile, es. sempre preparato)?
bool alreadyThere(CharacterBase base, CompendiumEntry e, AddPlace place, CreationCatalog c) {
  if (place == AddPlace.feat) return e.data['repeatable'] != true && base.build.feats.any((f) => f.id == e.id);
  final s = sheetSpells(base, c).all.where((s) => s.id == e.id).firstOrNull;
  return s != null && (place == AddPlace.book ? s.inBook : s.state != SpellState.book);
}

List<AddWarning> addWarnings(CharacterBase base, CompendiumEntry e, AddPlace place, CreationCatalog c) {
  AddWarning warn(String code, [int n = 0, int max = 0]) => (code: code, n: n, max: max);
  final b = base.build;
  if (place == AddPlace.feat) {
    final classes = sheetClasses(base, c);
    final features = {
      for (final k in classes) ...[
        if (k.data.spellcasting != null) 'spellcasting',
        for (final ch in [...k.data.choices, ...?k.subclass?.choices]) if (ch.level <= k.level) ?ch.featCategory,
      ],
    };
    final missing = missingFeatPrerequisites(FeatPrerequisite.fromData(e.data['prerequisite']),
        level: b.level, scores: finalAbilities(base), features: features);
    return [if (missing.isNotEmpty) warn('prerequisite')];
  }
  if (b.classes.isEmpty) return [warn('noClass')];
  final pick = b.classes.first, data = c.classData(pick.id), cls = c.entry(pick.id, 'class');
  // Una classe non visibile in Biblioteca: non si sa, quindi nessun avviso inventato.
  if (data == null || cls == null) return const [];
  if (data.spellcasting == null) return [warn('noMagic')];
  final cantrip = place == AddPlace.cantrips, level = CreationCatalog.spellLevel(e), max = highestSpellLevel(data, pick.level);
  final lists = spellListsOf(data, cls, pick.level, cantrips: cantrip);
  final now = cantrip ? b.spells.cantrips.length : b.spells.prepared.length;
  final most = cantrip ? cantripsKnown(data, pick.level) : preparedSpells(data, pick.level);
  return [
    if (!((e.data['classes'] as List?) ?? const []).any(lists.contains)) warn('offList'),
    if (level > max) warn('tooHigh', level, max),
    if (place != AddPlace.book && now >= most) warn('over', now + 1, most),
    if (place == AddPlace.prepared && data.spellcasting!.spellbook != null && !b.spells.book.contains(e.id)) warn('notInBook'),
  ];
}

/// Il personaggio con la voce in più; StateError se supera i limiti di salvataggio.
Character addFromLibrary(Character c, CompendiumEntry e, AddPlace place) {
  final b = c.base.build, s = b.spells;
  List<String> plus(List<String> l, AddPlace p) => place != p || l.contains(e.id) ? l : [...l, e.id];
  final after = c.copyWith(
    base: c.base.copyWith(
      build: b.copyWith(
        feats: place == AddPlace.feat ? [...b.feats, FeatPick(e.id, level: b.level < 1 ? 1 : b.level)] : null,
        spells: SpellPicks(
          cantrips: plus(s.cantrips, AddPlace.cantrips),
          prepared: plus(s.prepared, AddPlace.prepared),
          book: plus(s.book, AddPlace.book),
        ),
      ),
    ),
  );
  if (validateCharacter(after).isNotEmpty) throw StateError('limite');
  return after;
}

/// Da dove si può togliere l'incantesimo [id]: null = lo danno classe, specie o talento, non si
/// toglie. Un preparato che è anche nel libro si toglie prima dai preparati.
AddPlace? removablePlace(CharacterBase base, String id) {
  final s = base.build.spells;
  if (s.cantrips.contains(id)) return AddPlace.cantrips;
  if (s.prepared.contains(id)) return AddPlace.prepared;
  return s.book.contains(id) ? AddPlace.book : null;
}

Character removeSpell(Character c, String id) {
  final place = removablePlace(c.base, id), s = c.base.build.spells;
  List<String> less(List<String> l, AddPlace p) => place == p ? [for (final x in l) if (x != id) x] : l;
  return c.copyWith(
    base: c.base.copyWith(
      build: c.base.build.copyWith(
        spells: SpellPicks(cantrips: less(s.cantrips, AddPlace.cantrips), prepared: less(s.prepared, AddPlace.prepared), book: less(s.book, AddPlace.book)),
      ),
    ),
  );
}

/// Toglie il talento in posizione [index]: solo quelli aggiunti a mano.
Character removeFeat(Character c, int index) => c.copyWith(
      base: c.base.copyWith(build: c.base.build.copyWith(feats: [for (final (i, f) in c.base.build.feats.indexed) if (i != index || f.source != FeatSource.other) f])),
    );
