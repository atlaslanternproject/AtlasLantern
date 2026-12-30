// SCHEDA — i privilegi del personaggio salvato, fino al suo livello e con le scelte fatte
// (30/12/2026): classe, sottoclasse, specie e talenti. Le righe segnaposto della tabella
// ("Sottoclasse del…", "Privilegio della sottoclasse") non si mostrano: al loro posto ci sono i
// privilegi veri della sottoclasse. Nomi e testi li mette features_tab.dart. Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import 'sheet_build.dart';

class SheetFeature {
  const SheetFeature(this.feature, this.choices);
  final ClassFeature feature;

  /// Scelte fatte con questo privilegio (es. le Suppliche occulte).
  final List<SheetChoice> choices;
}

class SheetFeatureGroup {
  const SheetFeatureGroup(this.entryId, this.features, {this.level = 1, this.subclass = false, this.subclassMissing = false});

  /// Classe o sottoclasse.
  final String entryId;
  final List<SheetFeature> features;
  final int level;
  final bool subclass;

  /// La classe è al livello della sottoclasse ma non ce n'è una salvata.
  final bool subclassMissing;
}

const String _subclassRow = 'subclassFeature';

List<SheetFeature> _with(List<ClassFeature> features, List<SheetChoice> choices) {
  final given = <SheetChoice>{};
  return [
    for (final f in features)
      SheetFeature(f, [
        for (final c in choices)
          // Un privilegio che torna a più livelli tiene le scelte sulla prima riga.
          if (c.choice.feature == f.code && given.add(c)) c,
      ]),
  ];
}

/// Classe e sottoclasse, in ordine; una classe non visibile in Biblioteca manca dall'elenco.
List<SheetFeatureGroup> sheetFeatureGroups(CharacterBase base, CreationCatalog catalog) => [
      for (final c in sheetClasses(base, catalog)) ...[
        SheetFeatureGroup(
          c.pick.id,
          _with([for (final f in c.features) if (f.code != _subclassRow && !f.code.endsWith('Subclass')) f], c.choices),
          level: c.level,
          subclassMissing: c.pick.subclass == null && c.level >= c.data.subclassLevel,
        ),
        if (c.pick.subclass case final id?) SheetFeatureGroup(id, _with(c.subclassFeatures, c.subclassChoices), level: c.level, subclass: true),
      ],
    ];

/// Tratti della specie ottenuti fino al livello del personaggio.
List<SpeciesTrait> sheetTraits(CharacterBase base, CreationCatalog catalog) {
  final species = base.build.species == null ? null : catalog.speciesData(base.build.species!.id);
  return species == null ? const [] : speciesTraitsAt(species, base.build.level.clamp(1, 20));
}
