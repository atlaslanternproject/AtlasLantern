// SALI DI LIVELLO — il PUNTO UNICO che la pagina legge (30/12/2026): è la vista della creazione
// (stessi doppioni, stesse caselle, stessi conti) ma per un personaggio che esiste già e sale di
// UN livello nella classe [index]. Le scelte: level_up_choices.dart; i nomi: level_up_slots.dart;
// il personaggio che ne esce: level_up_result.dart. Solo Dart puro.
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../../../creation/domain/creation_choice.dart';
import '../../../creation/domain/creation_draft.dart';
import '../../../creation/domain/creation_grants.dart';
import '../../../creation/domain/creation_view.dart';
import '../character.dart';
import '../character_scores.dart';
import 'level_up_choices.dart';
import 'level_up_owned.dart';
import 'level_up_result.dart';
import 'level_up_slots.dart';

/// Segreti magici del Bardo (SRD 5.2.1 p. 33): i preparati anche da queste liste.
const String _magicalSecrets = 'magicalSecrets';
const List<String> _secretLists = ['cleric', 'druid', 'wizard'];

const int maxLevelOfCharacter = 20;

/// Si può salire: una classe e sotto il 20º livello.
bool canLevelUp(CharacterBase base) => base.build.classes.length == 1 && base.build.level < maxLevelOfCharacter;

/// Perché non si può salire (codice di levelBlocked nei testi); null = si può.
String? levelUpBlock(Character c, CreationCatalog catalog, {required bool editable}) {
  final classes = c.base.build.classes;
  if (!editable) return 'readonly';
  if (classes.isEmpty) return 'none';
  if (classes.length > 1) return 'many';
  if (c.base.build.level >= maxLevelOfCharacter) return 'max';
  return catalog.entry(classes.single.id, 'class') == null || catalog.classData(classes.single.id) == null ? 'hidden' : null;
}

class LevelUpView extends CreationView {
  LevelUpView(super.draft, super.catalog, this.base, {this.index = 0});

  /// Il personaggio com'è ora.
  final CharacterBase base;
  final int index;

  ClassPick get pick => base.build.classes[index];

  /// Livello nuovo nella classe e del personaggio.
  int get level => pick.level + 1;
  int get characterLevel => base.build.level + 1;

  @override
  CompendiumEntry? get cls => catalog.entry(pick.id, 'class');

  String? get subclassId => pick.subclass ?? draft.picks('subclass').firstOrNull;
  SubclassData? _sub(String? id) => id == null ? null : SubclassData.fromData(catalog.byId[id]?.data ?? const {});
  late final SubclassData? subclassData = _sub(subclassId);
  late final SubclassData? oldSubclassData = _sub(pick.subclass);

  /// Ciò che si lascia nella scelta [slot].
  List<String> left(String slot) => draft.picks(outSlot(slot));

  /// Il personaggio già salito, senza le scelte nuove: privilegi e incantesimi che arrivano da soli.
  late final CharacterBase _risen = risenBase(this);
  late final _skills = ownedSkills(_risen, catalog);

  /// Ciò che danno i privilegi della classe fino al livello nuovo.
  List<ClassGrant> get grantsOfClass => [
        for (final g in classData?.grants ?? const <ClassGrant>[]) if (g.level <= level) g,
        for (final ch in classData?.choices ?? const <ClassChoice>[])
          for (final o in ch.options) if (pick.choices[classChoiceKey(ch)]?.contains(o.code) ?? false) o.grants,
      ];

  /// Incantesimi della lista della classe: [only] = solo quel livello, null = da 1 al massimo.
  List<String> classSpells(int? only) {
    final data = classData, e = cls;
    if (data == null || e == null) return const [];
    final secrets = only == null && classFeaturesUpTo(data, level).any((f) => f.code == _magicalSecrets);
    final lists = [classSpellListCode(e.slug), if (secrets) ..._secretLists];
    return {
      for (final l in only != null ? [only] : [for (var l = highestSpellLevel(data, level); l >= 1; l--) l])
        for (final list in lists) ...catalog.spells(l, list: list),
    }.toList();
  }

  @override
  CompendiumEntry? textEntry(CreationChoice c) {
    final slot = c.id.startsWith('in.') ? c.id.substring(3) : c.id;
    if (slot.startsWith('sub.')) return catalog.byId[subclassId];
    return slot.startsWith('class.') ? cls : null;
  }

  @override
  Set<String> get skills => _skills.trained;

  late final List<CreationChoice> _choices = levelUpChoices(this, trained: _skills.trained, expert: _skills.expert);
  @override
  List<CreationChoice> get choices => _choices;

  late final List<CreationGrant> _grants = [
    ...ownedGrants(_risen, catalog),
    ...chosenGrants(draft, [for (final c in _choices) if (c.id != 'bookExtra') c]),
  ];
  @override
  List<CreationGrant> get grants => _grants;

  late final Map<String, int> _scores = {for (final MapEntry(:key, :value) in finalAbilities(result(this)).entries) key.code: value};
  @override
  Map<String, int> get scores => _scores;

  /// Il modo di aumentare i punteggi del talento scelto.
  AbilityIncrease? get increase =>
      AbilityIncrease.fromData(catalog.entry(draft.picks('feat').firstOrNull, 'feat')?.data['abilityIncrease']);

  @override
  bool choiceDone(CreationChoice c) {
    if (c.id != 'feat.abilities') return super.choiceDone(c);
    final inc = increase, n = <Ast, int>{};
    for (final code in draft.picks(c.id)) {
      if (Ast.byCode(code) case final a?) n[a] = (n[a] ?? 0) + 1;
    }
    return inc != null && isValidIncrease(inc, n);
  }

  /// Le scelte che mancano ancora (vuoto = si può andare avanti).
  late final List<CreationChoice> missing = [for (final c in _choices) if (!choiceDone(c)) c];

  /// Ciò che si può sostituire.
  late final List<LevelSwap> swaps =
      classData == null ? const [] : levelSwaps(base, pick, classData!, oldSubclassData, catalog);
}

/// La bozza dopo una modifica: toglie ciò che dipendeva da una scelta cambiata e ciò che non è più
/// ammesso, così non resta mai una scelta invisibile. Si ripete finché non cambia più niente.
CreationDraft cleanLevelDraft(LevelUpView v) {
  var now = v;
  for (var i = 0; i < 8; i++) {
    final kept = <String, List<String>>{};
    for (final c in now.choices) {
      final l = [
        for (final x in now.draft.picks(c.id))
          if (c.from.contains(x) && now.takenBy(c, x) == null) x,
      ].take(c.count).toList();
      if (l.isNotEmpty) kept[c.id] = l;
    }
    for (final s in now.swaps) {
      final l = [for (final x in now.left(s.slot)) if (s.owned.contains(x)) x];
      if (l.isNotEmpty) kept[outSlot(s.slot)] = l;
    }
    var next = const CreationDraft();
    for (final e in kept.entries) {
      next = next.withPicks(e.key, e.value);
    }
    final ids = {...kept.keys, ...now.draft.choices.keys, 'cantrips', 'prepared', 'book'};
    if (ids.every((id) => _same(next.picks(id), now.draft.picks(id)))) return now.draft;
    now = LevelUpView(next, v.catalog, v.base, index: v.index);
  }
  return now.draft;
}

bool _same(List<String> a, List<String> b) => a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);
