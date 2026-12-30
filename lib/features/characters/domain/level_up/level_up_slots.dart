// SALI DI LIVELLO — i nomi delle scelte di una salita e ciò che si può SOSTITUIRE (30/12/2026).
// Le scelte stanno nella stessa bozza della creazione (CreationDraft.choices):
//   "cantrips", "prepared", "book", "bookExtra"  SOLO gli incantesimi nuovi
//   "class.<chiave>", "sub.<chiave>"  solo le opzioni nuove di classe e sottoclasse
//   "subclass"                        la sottoclasse
//   "feat", "feat.<chiave>"           il talento del livello e le sue scelte
//   "lesson", "lesson.<chiave>"       il talento di origini di una supplica
//   "out.<nome>" e "in.<nome>"        ciò che si lascia e ciò che si prende al suo posto
// Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';

String outSlot(String slot) => 'out.$slot';
String inSlot(String slot) => 'in.$slot';

/// Privilegi che danno il talento del livello (nella tabella di tutte le classi).
const String asiFeature = 'abilityScoreImprovement';
const String epicBoonFeature = 'epicBoon';

/// Una cosa sostituibile: nome della scelta e codici che si hanno.
typedef LevelSwap = ({String slot, ClassChoice? choice, List<String> owned});

/// Che cosa si può sostituire (uno per riga) salendo di livello in [pick]. [sub] = sottoclasse che
/// si aveva già prima di salire.
List<LevelSwap> levelSwaps(CharacterBase base, ClassPick pick, ClassData cls, SubclassData? sub, CreationCatalog c) {
  final sc = cls.spellcasting;
  final style = [
    for (final f in base.build.feats)
      if (f.source == FeatSource.classFeature && c.byId[f.id]?.data['category'] == 'fightingStyle') f.id,
  ];
  List<String> owned(ClassChoice ch) => [...?pick.choices[classChoiceKey(ch)], if (ch.featCategory == 'fightingStyle') ...style];
  return [
    if (sc != null && sc.swapOnLevel.contains('prepared')) (slot: 'prepared', choice: null, owned: base.build.spells.prepared),
    if (sc != null && sc.swapOnLevel.contains('cantrips')) (slot: 'cantrips', choice: null, owned: base.build.spells.cantrips),
    for (final (prefix, choices) in [('class', cls.choices), ('sub', sub?.choices ?? const <ClassChoice>[])])
      for (final ch in choices)
        if (ch.change == ChoiceChange.levelUp && ch.level <= pick.level)
          (slot: '$prefix.${classChoiceKey(ch)}', choice: ch, owned: _free(ch, owned(ch))),
  ].where((s) => s.owned.isNotEmpty).toList();
}

/// Un'opzione che serve a un'altra già presa non si può lasciare (SRD 5.2.1 p. 71).
List<String> _free(ClassChoice ch, List<String> owned) => [
      for (final code in owned)
        if (!ch.options.any((o) => owned.contains(o.code) && o.prerequisite?['invocation'] == code)) code,
    ];
