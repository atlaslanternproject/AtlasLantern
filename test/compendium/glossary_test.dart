// Glossario (29/12/2026, Parte 2): OGNI termine del glossario SRD 5.2.1 (pp. 176–191, elenco qui
// sotto, "Save" compreso come altro nome di "Saving Throw") ha UNA voce GLO con una definizione in
// italiano e in inglese (sua o della voce che richiama, visibile da ospite); nessun nome doppio;
// i codici del "?" (GlossaryTerm) puntano al termine giusto; il "?" è 48×48, ha il nome per i
// lettori di schermo e apre la definizione senza rete (pacchetti dell'app).
// Se fallisce: tool/compendium/source/glossary.json o lib/compendium/domain/glossary.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/glossary.dart';
import 'package:atlaslantern_flutter/compendium/presentation/glossary/glossary_help.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Termini del glossario SRD 5.2.1 (inglese, con il tag tra parentesi quadre).
const List<String> srdGlossary = [
  'Ability Check',
  'Ability Score and Modifier',
  'Action',
  'Advantage',
  'Adventure',
  'Alignment',
  'Ally',
  'Area of Effect',
  'Armor Class',
  'Armor Training',
  'Attack [Action]',
  'Attack Roll',
  'Attitude',
  'Attunement',
  'Blinded [Condition]',
  'Blindsight',
  'Bloodied',
  'Bonus Action',
  'Breaking Objects',
  'Bright Light',
  'Burning [Hazard]',
  'Burrow Speed',
  'Campaign',
  'Cantrip',
  'Carrying Capacity',
  'Challenge Rating',
  'Character Sheet',
  'Charmed [Condition]',
  'Climbing',
  'Climb Speed',
  'Concentration',
  'Condition',
  'Cone [Area of Effect]',
  'Cover',
  'Crawling',
  'Creature',
  'Creature Type',
  'Critical Hit',
  'Cube [Area of Effect]',
  'Curses',
  'Cylinder [Area of Effect]',
  'D20 Test',
  'Damage',
  'Damage Roll',
  'Damage Threshold',
  'Damage Types',
  'Darkness',
  'Darkvision',
  'Dash [Action]',
  'Dead',
  'Deafened [Condition]',
  'Death Saving Throw',
  'Dehydration [Hazard]',
  'Difficult Terrain',
  'Difficulty Class',
  'Dim Light',
  'Disadvantage',
  'Disengage [Action]',
  'Dodge [Action]',
  'Emanation [Area of Effect]',
  'Encounter',
  'Enemy',
  'Exhaustion [Condition]',
  'Experience Points',
  'Expertise',
  'Falling [Hazard]',
  'Flying',
  'Fly Speed',
  'Friendly [Attitude]',
  'Frightened [Condition]',
  'Grappled [Condition]',
  'Grappling',
  'Hazard',
  'Healing',
  'Heavily Obscured',
  'Help [Action]',
  'Heroic Inspiration',
  'Hide [Action]',
  'High Jump',
  'Hit Point Dice',
  'Hit Points',
  'Hostile [Attitude]',
  'Hover',
  'Illusions',
  'Immunity',
  'Improvised Weapons',
  'Incapacitated [Condition]',
  'Indifferent [Attitude]',
  'Influence [Action]',
  'Initiative',
  'Invisible [Condition]',
  'Jumping',
  'Knocking Out a Creature',
  'Lightly Obscured',
  'Line [Area of Effect]',
  'Long Jump',
  'Long Rest',
  'Magic [Action]',
  'Magical Effect',
  'Malnutrition [Hazard]',
  'Monster',
  'Nonplayer Character',
  'Object',
  'Occupied Space',
  'Opportunity Attacks',
  'Paralyzed [Condition]',
  'Passive Perception',
  'Per Day',
  'Petrified [Condition]',
  'Player Character',
  'Poisoned [Condition]',
  'Possession',
  'Proficiency',
  'Prone [Condition]',
  'Reach',
  'Reaction',
  'Ready [Action]',
  'Resistance',
  'Restrained [Condition]',
  'Ritual',
  'Round Down',
  'Saving Throw',
  'Search [Action]',
  'Shape-Shifting',
  'Short Rest',
  'Simultaneous Effects',
  'Size',
  'Skill',
  'Speed',
  'Spell',
  'Spell Attack',
  'Spellcasting Focus',
  'Sphere [Area of Effect]',
  'Stable',
  'Stat Block',
  'Study [Action]',
  'Stunned [Condition]',
  'Suffocation [Hazard]',
  'Surprise',
  'Swimming',
  'Swim Speed',
  'Target',
  'Telepathy',
  'Teleportation',
  'Temporary Hit Points',
  'Tremorsense',
  'Truesight',
  'Unarmed Strike',
  'Unconscious [Condition]',
  'Unoccupied Space',
  'Utilize [Action]',
  'Vulnerability',
  'Weapon',
  'Weapon Attack',
  'Save',
];

CompendiumData _data() {
  final m = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;
  return CompendiumData([
    for (final v in m.values)
      CompendiumPack.fromJson(jsonDecode(File('assets/compendium/${(v as Map)['file']}').readAsStringSync()) as Map<String, Object?>),
  ]);
}

void main() {
  final data = _data();
  final guest = {for (final e in data.guestVisible) e.id: e};
  final terms = [for (final e in data.byId.values) if (e.type == glossaryType) e];

  test('155 termini SRD, 154 voci (Save è un altro nome di Saving Throw)', () {
    expect(srdGlossary.length, 155);
    expect(terms.length, 154);
  });

  test('ogni termine SRD ha una voce con la definizione IT ed EN', () {
    for (final t in srdGlossary) {
      final found = terms.where((e) => e.name['en'] == t || (e.aliases['en'] ?? const []).contains(t)).toList();
      expect(found.length, 1, reason: '$t: voci trovate ${found.length}');
      final g = found.single;
      final target = guest[glossaryRef(g)];
      for (final lang in ['it', 'en']) {
        expect(glossaryDefinition(g, target, lang), isNotNull, reason: '$t ($lang): manca la definizione');
      }
    }
  });

  test('nessun nome doppio, in italiano e in inglese', () {
    for (final lang in ['it', 'en']) {
      final names = terms.map((e) => e.name[lang]!.toLowerCase()).toList();
      expect(names.toSet().length, names.length, reason: lang);
    }
  });

  test('i codici del "?" puntano al termine giusto', () {
    const expected = {
      GlossaryTerm.abilityScore: 'Ability Score and Modifier', GlossaryTerm.armorClass: 'Armor Class',
      GlossaryTerm.armorTraining: 'Armor Training', GlossaryTerm.attunement: 'Attunement',
      GlossaryTerm.cantrip: 'Cantrip', GlossaryTerm.concentration: 'Concentration',
      GlossaryTerm.creatureType: 'Creature Type', GlossaryTerm.difficultyClass: 'Difficulty Class',
      GlossaryTerm.heroicInspiration: 'Heroic Inspiration', GlossaryTerm.hitPointDice: 'Hit Point Dice',
      GlossaryTerm.hitPoints: 'Hit Points', GlossaryTerm.initiative: 'Initiative',
      GlossaryTerm.passivePerception: 'Passive Perception', GlossaryTerm.proficiency: 'Proficiency',
      GlossaryTerm.ritual: 'Ritual', GlossaryTerm.savingThrow: 'Saving Throw', GlossaryTerm.size: 'Size',
      GlossaryTerm.skill: 'Skill', GlossaryTerm.speed: 'Speed',
    };
    expected.forEach((id, en) => expect(data.byId[id]?.name['en'], en, reason: id));
  });

  testWidgets('il "?" è 48×48, ha il nome per i lettori di schermo e apre la definizione', (t) async {
    SharedPreferences.setMockInitialValues({});
    final h = t.ensureSemantics();
    await t.pumpWidget(ProviderScope(
      overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue(null)],
      child: MaterialApp(
        theme: buildAppTheme(light: false),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: GlossaryHelpButton(termId: GlossaryTerm.savingThrow))),
      ),
    ));
    await t.pumpAndSettle();
    final button = find.byKey(const Key('glossary-help-${GlossaryTerm.savingThrow}'));
    expect(t.getSize(button), const Size(48, 48));
    expect(find.byTooltip("Che cos'è: Tiro salvezza?"), findsOneWidget);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.text('Tiro salvezza'), findsOneWidget);
    expect(find.byKey(const Key('glossary-open-entry')), findsOneWidget);
    expect(find.text('Ho capito'), findsOneWidget);
    h.dispose();
  });
}
