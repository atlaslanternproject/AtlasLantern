// SCHEDA — ciò che il personaggio salvato ha ottenuto da classi, sottoclassi e scelte fino al suo
// livello (30/12/2026): lo leggono numeri, abilità, lingue e privilegi. Un posto solo per le
// chiavi delle scelte. Una classe non più visibile in Biblioteca si salta. Solo Dart puro.
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';

/// Una scelta salvata: la domanda e i codici scelti.
typedef SheetChoice = ({ClassChoice choice, List<String> picks});

class SheetClass {
  SheetClass(this.pick, this.data, this.subclass);
  final ClassPick pick;
  final ClassData data;
  final SubclassData? subclass;

  int get level => pick.level.clamp(1, 20);
  List<ClassFeature> get features => classFeaturesUpTo(data, level);
  List<ClassFeature> get subclassFeatures => [for (final f in subclass?.features ?? const <ClassFeature>[]) if (f.level <= level) f];

  List<SheetChoice> _saved(List<ClassChoice> choices) => [
        for (final ch in choices)
          if (ch.level <= level)
            if (pick.choices[classChoiceKey(ch)] case final p? when p.isNotEmpty) (choice: ch, picks: p),
      ];
  late final List<SheetChoice> choices = _saved(data.choices);
  late final List<SheetChoice> subclassChoices = _saved(subclass?.choices ?? const []);

  /// Opzioni scelte (es. Ordine divino: Protettore).
  Iterable<ClassOption> get options => [...choices, ...subclassChoices].expand((c) => c.choice.options.where((o) => c.picks.contains(o.code)));

  /// Privilegi già ottenuti che cambiano un numero (REG066): codice → bonus.
  late final Map<String, FeatureBonus> bonuses = {for (final f in [...features, ...subclassFeatures]) f.code: ?featureBonuses[f.code]};

  List<ClassGrant> get grants => [for (final g in data.grants) if (g.level <= level) g, for (final o in options) o.grants];
}

List<SheetClass> sheetClasses(CharacterBase base, CreationCatalog catalog) => [
      for (final p in base.build.classes)
        if (catalog.classData(p.id) case final data?)
          SheetClass(p, data, p.subclass == null ? null : SubclassData.fromData(catalog.byId[p.subclass]?.data ?? const {})),
    ];

/// Talenti del personaggio visibili in Biblioteca.
List<CompendiumEntry> sheetFeats(CharacterBase base, CreationCatalog catalog) => [for (final f in base.build.feats) ?catalog.entry(f.id, 'feat')];
