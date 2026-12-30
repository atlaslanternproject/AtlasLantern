// SCHEDA — gli incantesimi del personaggio salvato, ognuno con stato e PROVENIENZA (30/12/2026).
// Prima la scheda non li mostrava, anche se erano salvati. Da dove si leggono:
// - scelti nella classe: build.spells (trucchetti, preparati, libro);
// - sempre preparati: privilegi e opzioni della classe (data.grants), sottoclasse (data.spells e
//   spellOptions), specie (REG061), talenti (scelte del talento);
// - fuori lista: aggiunti a mano dalla Biblioteca (build.spells, come quelli della classe);
// - incantesimi scelti con un'opzione (es. Patto del tomo): scelte della classe.
// Tutto dipende dal LIVELLO salvato, mai dal 1° livello fisso. Un incantesimo che arriva da più
// parti è una riga sola con più provenienze. Una voce che non è più visibile in Biblioteca resta
// nell'elenco con [SheetSpell.entry] null: la scheda lo dice, non sparisce mai in silenzio.
// Nessuna classe citata per nome: vale anche per le voci private. Solo Dart puro.
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../class_spell_lists.dart';

/// Stato di un incantesimo, dal più debole al più forte (se arriva da più parti vince l'ultimo).
enum SpellState { book, prepared, always, cantrip }

/// Da dove arriva.
enum SpellOrigin { classe, sottoclasse, specie, supplica, privilegio, talento, aggiunto }

/// Privilegio del Warlock: le sue opzioni hanno un'etichetta propria ("Supplica").
const String _invocations = 'eldritchInvocations';

final RegExp _spellCode = RegExp(r'^(CAN|SPL)\d+$');

class SpellSource {
  const SpellSource(this.origin, {this.entryId, this.name = const {}});
  final SpellOrigin origin;

  /// Voce che lo dà (classe, sottoclasse, specie, talento).
  final String? entryId;

  /// Nome del privilegio o dell'opzione, per lingua (es. "Patto del tomo").
  final Map<String, String> name;

  @override
  bool operator ==(Object other) => other is SpellSource && other.origin == origin && other.entryId == entryId && '${other.name}' == '$name';

  @override
  int get hashCode => Object.hash(origin, entryId, '$name');
}

class SheetSpell {
  SheetSpell(this.id, this.entry);
  final String id;

  /// null = non è (più) visibile in Biblioteca.
  final CompendiumEntry? entry;
  SpellState state = SpellState.book;

  /// È nel libro degli incantesimi (anche se oggi è preparato).
  bool inBook = false;
  final Set<SpellSource> sources = {};

  /// 0 = trucchetto; null = non si sa (voce non visibile).
  int? get level => entry == null ? (id.startsWith('CAN') ? 0 : null) : CreationCatalog.spellLevel(entry!);
}

class SheetSpells {
  const SheetSpells(this.all, {required this.hasBook});
  final List<SheetSpell> all;

  /// La classe ha un libro degli incantesimi (o ce n'è uno salvato).
  final bool hasBook;

  List<SheetSpell> of(SpellState s) => [for (final x in all) if (x.state == s) x];

  /// Tutti quelli scritti nel libro.
  List<SheetSpell> get book => [for (final x in all) if (x.inBook) x];
  Set<SpellOrigin> get origins => {for (final o in SpellOrigin.values) if (all.any((s) => s.sources.any((x) => x.origin == o))) o};
}

SheetSpells sheetSpells(CharacterBase base, CreationCatalog catalog) {
  final b = base.build;
  final byId = <String, SheetSpell>{};
  void add(String id, SpellState state, SpellSource source, {bool book = false}) {
    final s = byId[id] ??= SheetSpell(id, catalog.entry(id, 'spell'));
    final real = s.level == 0 ? SpellState.cantrip : state;
    if (real.index > s.state.index) s.state = real;
    s.inBook |= book;
    s.sources.add(source);
  }

  var hasBook = b.spells.book.isNotEmpty;
  final pickOne = b.classes.firstOrNull;
  final fromClass = SpellSource(SpellOrigin.classe, entryId: pickOne?.id);
  final data = pickOne == null ? null : catalog.classData(pickOne.id), cls = catalog.entry(pickOne?.id, 'class');

  /// Fuori dalle liste della classe = aggiunto a mano dalla Biblioteca (library_add.dart).
  SpellSource first(String id) {
    final e = catalog.entry(id, 'spell');
    if (e == null) return fromClass;
    if (pickOne == null) return const SpellSource(SpellOrigin.aggiunto);
    if (data == null || cls == null) return fromClass;
    final lists = spellListsOf(data, cls, pickOne.level, cantrips: CreationCatalog.spellLevel(e) == 0);
    return ((e.data['classes'] as List?) ?? const []).any(lists.contains) ? fromClass : const SpellSource(SpellOrigin.aggiunto);
  }

  for (final id in b.spells.cantrips) {
    add(id, SpellState.cantrip, first(id));
  }
  for (final id in b.spells.prepared) {
    add(id, SpellState.prepared, first(id));
  }
  for (final id in b.spells.book) {
    add(id, SpellState.book, first(id), book: true);
  }
  for (final pick in b.classes) {
    final cls = catalog.classData(pick.id);
    final sub = pick.subclass == null ? null : SubclassData.fromData(catalog.byId[pick.subclass]?.data ?? const {});
    hasBook |= cls?.spellcasting?.spellbook != null;
    if (cls != null) {
      for (final g in cls.grants) {
        if (g.level > pick.level) continue;
        final name = cls.features.where((f) => f.code == g.feature).firstOrNull?.name ?? const <String, String>{};
        for (final id in g.spells) {
          add(id, SpellState.always, SpellSource(SpellOrigin.privilegio, name: name));
        }
      }
    }
    _choices(pick.choices, pick.level, cls?.choices ?? const [], cls?.features ?? const [], add);
    if (sub == null) continue;
    final from = SpellSource(SpellOrigin.sottoclasse, entryId: pick.subclass);
    final chosen = {for (final l in pick.choices.values) ...l};
    for (final byLevel in [sub.spells, for (final o in sub.spellOptions) if (chosen.contains(o.code)) o.spells]) {
      for (final MapEntry(:key, :value) in byLevel.entries) {
        if (key > pick.level) continue;
        for (final id in value) {
          add(id, SpellState.always, from);
        }
      }
    }
    _choices(pick.choices, pick.level, sub.choices, sub.features, add, subclass: pick.subclass);
  }
  if (b.species case final sp?) {
    if (catalog.speciesData(sp.id) case final data?) {
      for (final id in speciesSpellsAt(data, b.level.clamp(1, 20), option: sp.option)) {
        add(id, SpellState.always, SpellSource(SpellOrigin.specie, entryId: sp.id));
      }
    }
  }
  for (final f in b.feats) {
    final effects = (catalog.entry(f.id, 'feat')?.data['effects'] as List?) ?? const [];
    final given = [
      for (final l in f.choices.values) ...l,
      for (final e in effects.whereType<Map>())
        for (final x in (e['spells'] as List?) ?? const []) '$x',
    ];
    for (final id in given.where(_spellCode.hasMatch)) {
      add(id, SpellState.always, SpellSource(SpellOrigin.talento, entryId: f.id));
    }
  }
  return SheetSpells(byId.values.toList(), hasBook: hasBook);
}

/// Incantesimi dati dalle scelte dei privilegi: quelli scelti direttamente (pick "spell") e quelli
/// di un'opzione (fissi in grants.spells, a scelta in grants.picks con la chiave dell'opzione).
void _choices(Map<String, List<String>> saved, int level, List<ClassChoice> choices, List<ClassFeature> features,
    void Function(String id, SpellState state, SpellSource source) add, {String? subclass}) {
  for (final ch in choices) {
    if (ch.level > level) continue;
    SpellSource source(Map<String, String> name) => subclass != null
        ? SpellSource(SpellOrigin.sottoclasse, entryId: subclass)
        : SpellSource(ch.feature == _invocations ? SpellOrigin.supplica : SpellOrigin.privilegio, name: name);
    final picks = saved[classChoiceKey(ch)] ?? const <String>[];
    if (ch.pick == 'spell') {
      final name = features.where((f) => f.code == ch.feature).firstOrNull?.name ?? const <String, String>{};
      for (final id in picks) {
        add(id, SpellState.always, source(name));
      }
    }
    for (final o in ch.options.where((o) => picks.contains(o.code))) {
      final given = [
        ...o.grants.spells,
        for (final p in o.grants.picks)
          ...?saved[choiceKey(o.code, ch.level, pick: p.level == 0 ? 'cantrip' : 'spell', spellLevel: p.level == 0 ? null : p.level)],
      ];
      for (final id in given) {
        add(id, SpellState.always, source(o.name));
      }
    }
  }
}
