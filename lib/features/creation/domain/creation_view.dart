// CREAZIONE — il PUNTO UNICO che ogni passo legge (30/12/2026): voci visibili, scelte, cose già
// ottenute con la provenienza, doppioni e passi completi. Si ricalcola a ogni cambio della bozza.
// - una voce già ottenuta da un'altra fonte si vede ma non si sceglie ([takenBy]);
// - un doppione nato dopo (es. prima la classe, poi il background) sta in [problems]: il passo
//   torna incompleto e la frase spiega cosa cambiare. Vince ciò che arriva da solo, poi la
//   scelta del passo che viene prima;
// - un doppione fra due competenze FISSE (Ladro + Criminale: arnesi da scasso) sta in
//   [fixedDuplicates]: l'SRD 5.2.1 non dice come sostituirlo, quindi si avvisa e non si blocca
//   (DA-CONFERMARE punto 63).
// Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';
import 'creation_choices.dart';
import 'creation_draft.dart';
import 'creation_grants.dart';
import 'creation_options.dart';
import 'creation_steps.dart';

class CreationView {
  CreationView(this.draft, this.catalog);

  final CreationDraft draft;
  final CreationCatalog catalog;

  CompendiumEntry? get cls => catalog.entry(draft.classId, 'class');
  CompendiumEntry? get background => catalog.entry(draft.backgroundId, 'background');
  CompendiumEntry? get species => catalog.entry(draft.speciesId, 'species');
  ClassData? get classData => cls == null ? null : catalog.classData(cls!.id);
  SpeciesData? get speciesData => species == null ? null : catalog.speciesData(species!.id);

  late final List<CreationGrant> _fixed = fixedGrants(draft, catalog);

  /// Abilità possedute, da qualunque fonte (servono alla Maestria).
  late final Set<String> skills = {
    for (final g in [..._fixed, ...chosenGrants(draft, creationChoices(draft, catalog))])
      if (g.kind == GrantKind.skill) g.id,
  };

  late final List<CreationChoice> choices = creationChoices(draft, catalog, skills: skills);

  /// Tutto ciò che il personaggio ha già, con la provenienza.
  late final List<CreationGrant> grants = [..._fixed, ...chosenGrants(draft, choices)];

  /// La voce che ha il testo della scelta [c] (la classe; salendo di livello anche la sottoclasse).
  CompendiumEntry? textEntry(CreationChoice c) => c.id.startsWith('class.') ? cls : null;

  List<CreationChoice> choicesOf(CreationStep s) => [for (final c in choices) if (c.step == s) c];
  CreationChoice? choice(String id) => choices.where((c) => c.id == id).firstOrNull;

  bool _clash(CreationChoice c, String code, CreationGrant g) {
    if (g.slot == c.id || g.id != code || g.kind != c.grantKind(code)) return false;
    // I preparati si scelgono dal libro: averli in tutti e due è giusto.
    if (c.id == 'book' && g.slot == 'prepared') return false;
    return g.kind != GrantKind.feat || catalog.byId[code]?.data['repeatable'] != true;
  }

  /// Da dove arriva già [code] (null = si può scegliere).
  CreationGrant? takenBy(CreationChoice c, String code) => grants.where((g) => _clash(c, code, g)).firstOrNull;

  /// Codici che si possono ancora scegliere (compresi quelli già scelti qui).
  List<String> freeOf(CreationChoice c) => [for (final x in c.from) if (takenBy(c, x) == null) x];

  /// Quante ne servono: il numero della regola, o meno se la Biblioteca non ne ha abbastanza.
  int needed(CreationChoice c) {
    final free = freeOf(c).length;
    return free < c.count ? free : c.count;
  }

  /// La Biblioteca non ha abbastanza voci per questa scelta (si avvisa: decide il DM). I preparati
  /// dal libro si aspettano semplicemente che il libro sia pieno.
  bool short(CreationChoice c) => freeOf(c).length < c.count && !(c.id == 'prepared' && choice('book') != null);

  late final List<CreationProblem> problems = [
    for (final (i, c) in choices.indexed)
      for (final code in draft.picks(c.id))
        if (!c.from.contains(code))
          CreationProblem(c, code)
        else if (grants.where((g) => _clash(c, code, g) && (g.slot == null || choices.indexWhere((x) => x.id == g.slot) < i)).firstOrNull
            case final g?)
          CreationProblem(c, code, by: g),
  ];

  /// Doppioni fra competenze che arrivano da sole: solo un avviso.
  late final List<(CreationGrant, CreationGrant)> fixedDuplicates = [
    for (final (i, a) in _fixed.indexed)
      for (final b in _fixed.skip(i + 1))
        if (a.kind == b.kind && a.id == b.id && a.kind != GrantKind.feat && a.kind != GrantKind.spellList) (a, b),
  ];

  bool choiceDone(CreationChoice c) {
    final picks = draft.picks(c.id);
    final book = c.id == 'prepared' ? choice('book') : null;
    if (book != null && !choiceDone(book)) return false;
    return picks.length == needed(c) && picks.toSet().length == picks.length && !problems.any((p) => p.choice.id == c.id);
  }

  /// Punteggi finali: serie standard più gli aumenti del background.
  late final Map<String, int> scores = scoresWithBackground(draft.scores, background, draft.bgIncrease);

  late final Set<CreationStep> done = {for (final s in CreationStep.values) if (stepDone(s, this)) s};
}
