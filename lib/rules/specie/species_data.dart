// SPECIE — dati di una specie letti dal compendio (24/12/2026). Dati nel JSON
// (tool/compendium/source/species/), comportamento nelle regole REG060–064 di questa cartella.
// Schema di `data` (solo codici e numeri; i nomi dei tratti sono nelle traduzioni):
//   creatureType "humanoid"
//   sizes        ["medium"] oppure ["medium", "small"] (due = si sceglie quando si crea)
//   speed        30            Velocità in piedi
//   traits       [{code: "breathWeapon", level: 1 (livello del personaggio in cui arriva),
//                  uses: "pb" | 1 (bonus di competenza o un numero), recharge: "shortRest" |
//                  "longRest", range: 60 (scurovisione, in piedi),
//                  damage/resist: "DMG009" | "choice" (dal tipo scelto), conditions: ["CND005"],
//                  skills: ["ABL010", …] (se ne sceglie una; [] = qualsiasi), feat: {category,
//                  recommended}, dice: "1d10" (cresce come i trucchetti, REG063), save: "AST002",
//                  dcAbility: "AST003", hpPerLevel: 1, speedBonus: 10, size: "large",
//                  tremorsense: 60, action: "bonus" | "reaction", ability: "AST003" (+ modificatore),
//                  carrySizeUp: 1, saves: [AST…], rule: "REG006", spells: {"1": ["CAN033"]}}]
//   choice       {trait: "elvenLineage", spellAbility: ["AST004", "AST005", "AST006"],
//                 options: [{code: "drow", damage/resist, darkvision: 120, speed: 35,
//                 dice, conditions, uses, recharge, spells: {"1": […], "3": […], "5": […]}}]}
// Ogni codice di un'altra voce (SPL, CAN, CND, DMG, ABL, AST, TLN) va anche in `links`.
// Test: test/rules/specie/species_data_test.dart. Solo Dart puro.
import '../carico/reg031_carico.dart';
import '../oggetti/reg033_usi_cariche.dart';
import 'species_check.dart';

export 'species_check.dart';

/// Tipo delle voci nel compendio.
const String speciesType = 'species';

/// Usi di un tratto o di un'opzione: "pb" = pari al bonus di competenza (REG062).
class SpeciesUses {
  const SpeciesUses({this.uses, this.recharge = Recharge.none});

  /// null = senza limite; 0 = bonus di competenza; altrimenti il numero.
  final int? uses;
  final Recharge recharge;

  bool get limited => uses != null;

  static SpeciesUses of(Map d) => SpeciesUses(
        uses: switch (d['uses']) { 'pb' => 0, final int n => n, _ => null },
        recharge: Recharge.values.where((r) => r.name == d['recharge']).firstOrNull ?? Recharge.none,
      );
}

/// Incantesimi per livello del personaggio: {1: [CAN016], 3: [SPL034], 5: [SPL097]}.
Map<int, List<String>> _spells(Object? raw) => {
      for (final MapEntry(:key, :value) in ((raw as Map?) ?? const {}).entries)
        int.parse('$key'): [for (final s in value as List) '$s'],
    };

class SpeciesTrait {
  const SpeciesTrait(this.code, this.level, this.uses, this.raw);

  final String code;
  final int level;
  final SpeciesUses uses;

  /// Tutti i campi del tratto (range, dice, damage…), letti dalle regole che li usano.
  final Map raw;

  Map<int, List<String>> get spells => _spells(raw['spells']);
}

class SpeciesOption {
  const SpeciesOption(this.code, this.uses, this.raw);

  final String code;
  final SpeciesUses uses;
  final Map raw;

  Map<int, List<String>> get spells => _spells(raw['spells']);
}

class SpeciesData {
  const SpeciesData({required this.sizes, required this.speed, required this.traits, this.choiceTrait, this.options = const [], this.spellAbility = const []});

  final List<CreatureSize> sizes;
  final int speed;
  final List<SpeciesTrait> traits;

  /// Tratto con la scelta interna (discendenza, lignaggio, retaggio…); null se non c'è.
  final String? choiceTrait;
  final List<SpeciesOption> options;

  /// Caratteristiche da incantatore fra cui scegliere (AST…).
  final List<String> spellAbility;

  SpeciesTrait? trait(String code) => traits.where((t) => t.code == code).firstOrNull;
  SpeciesOption? option(String? code) => options.where((o) => o.code == code).firstOrNull;

  /// Lettura dei dati; null se non sono validi (vedi [speciesProblems]).
  static SpeciesData? fromData(Map<String, Object?> d) {
    if (speciesProblems(d).isNotEmpty) return null;
    final choice = d['choice'] as Map?;
    return SpeciesData(
      sizes: [for (final s in d['sizes']! as List) CreatureSize.values.byName('$s')],
      speed: (d['speed']! as num).toInt(),
      traits: [
        for (final t in (d['traits']! as List).cast<Map>())
          SpeciesTrait('${t['code']}', (t['level'] as num?)?.toInt() ?? 1, SpeciesUses.of(t), t),
      ],
      choiceTrait: choice?['trait'] as String?,
      options: [for (final o in ((choice?['options'] as List?) ?? const []).cast<Map>()) SpeciesOption('${o['code']}', SpeciesUses.of(o), o)],
      spellAbility: [for (final a in (choice?['spellAbility'] as List?) ?? const []) '$a'],
    );
  }
}
