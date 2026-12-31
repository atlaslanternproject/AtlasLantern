// SCHEDA IN PDF — i dati dei fogli, letti UNA volta dal personaggio (31/12/2026). Usa gli stessi
// calcoli della scheda (domain/sheet/): se un numero qui è sbagliato, lo è anche lì. Quello che non
// si può calcolare resta vuoto, da scrivere a mano. Gli incantesimi: paper_spell_rows.dart.
import 'package:flutter/widgets.dart';
import '../../../../../compendium/presentation/species_facts.dart' show speciesTraitLabel;
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../../settings/provider/regional_provider.dart';
import '../../../domain/character.dart';
import '../../../domain/character_scores.dart';
import '../../../domain/inventory_weight.dart';
import '../../../domain/sheet/sheet_attacks.dart';
import '../../../domain/sheet/sheet_build.dart';
import '../../../domain/sheet/sheet_casting.dart';
import '../../../domain/sheet/sheet_features.dart';
import '../../../domain/sheet/sheet_numbers.dart';
import '../../../domain/sheet/sheet_skills.dart';
import '../../character_labels.dart';
import '../../inventory/item_label.dart';
import '../battle/attack_words.dart';
import '../features/sheet_feature_row.dart' show localName;
import 'paper_spell_rows.dart';

/// Armi scritte sul foglio 1 (di più non ci stanno: le altre sono nella borsa).
const int maxPaperWeapons = 6;

/// Oggetti per ogni foglio della borsa.
const int bagRowsPerSheet = 38;

typedef PaperWeapon = ({String name, String bonus, String damage});
typedef PaperItem = ({String name, int quantity, String place, String weight});

class SheetPaperData {
  SheetPaperData(BuildContext context, this.character, this.catalog, Map<String, SpellAction> actions, AtlasFormats f, {this.player = ''}) {
    final l10n = context.l10n, lang = Localizations.localeOf(context).languageCode;
    final base = character.base, b = base.build, level = sheetLevel(base);
    final names = CreationNames.of(context, catalog);
    final classesOf = sheetClasses(base, catalog), n = sheetNumbers(character, catalog);
    String title(String? id) => catalog.byId[id]?.displayName(lang) ?? '';
    String list(Iterable<String> l) => l.where((x) => x.isNotEmpty).join(', ');
    String feet(int v) => f.length(v.toDouble());

    name = base.name;
    classes = list([for (final c in classesOf) l10n.creationClassLevel(title(c.pick.id), c.level)]);
    background = title(b.background?.id);
    species = characterWho(context, catalog, base).split(', ').firstOrNull ?? '';
    alignment = switch (base.story['alignment']) { final a? when a.isNotEmpty => names.alignment(a), _ => '' };
    story = base.story;
    scores = finalAbilities(base);
    skills = sheetSkills(base, catalog);
    skillName = (s) => names.entry(s.code);
    proficiency = level == null ? '' : signedPlus(proficiencyBonus(level));
    numbers = {
      if (n.hp case final v?) 'hp': '${v.value}',
      if (n.ac case final v?) 'ac': '${v.value}',
      if (n.initiative case final v?) 'initiative': signedPlus(v.value),
      if (n.speed case final v?) 'speed': feet(v.value),
    };
    hitDice = [for (final c in classesOf) '${c.level}d${c.data.hitDie}'].join(' + ');

    final words = AttackWords(l10n, catalog, lang, feet);
    final attacks = sheetAttacks(character, catalog, actions);
    weapons = [
      for (final a in attacks)
        if (a.kind == AttackKind.weapon)
          (
            name: words.name(a),
            bonus: a.hit == null ? '' : signedPlus(a.hit!.value),
            damage: list(['${a.damage} ${title(a.damage.type?.code).toLowerCase()}'.trim(), if (a.twoHands case final t?) l10n.attackTwoHands('$t')]),
          ),
    ];

    CompendiumEntry? lookup(String id) => catalog.byId[id];
    coins = list([for (final c in Coin.values.reversed) if (character.play.coins(c) > 0) '${character.play.coins(c)} ${l10n.ruleCoinAbbr(c.code)}']);
    items = [
      for (final i in character.play.items.values)
        (
          name: itemLabel(l10n, i, lookup, lang),
          quantity: i.quantity,
          place: i.containerId == null ? l10n.inventoryOnPerson : itemLabel(l10n, character.play.items[i.containerId] ?? i, lookup, lang),
          weight: f.weight(rowWeightLb(i, lookup)),
        ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    equipment = list([for (final i in items) i.quantity == 1 ? i.name : '${i.name} × ${i.quantity}']);
    load = f.weight(totalLoadLb(character, lookup));

    final traits = [for (final t in sheetTraits(base, catalog)) speciesTraitLabel(l10n, t)];
    features = [
      for (final g in sheetFeatureGroups(base, catalog))
        if (g.features.isNotEmpty) (title(g.entryId), list({for (final x in g.features) localName(x.feature.name, lang)})),
      if (traits.isNotEmpty) (title(b.species?.id), list(traits)),
      if (b.feats.isNotEmpty) (l10n.pdfFeats, list([for (final e in sheetFeats(base, catalog)) e.displayName(lang)])),
    ];
    final senses = sheetSenses(base, catalog);
    training = <String>[
      list(senses.languages.map(names.entry)),
      list({for (final (i, c) in classesOf.indexed) ...[if (i == 0) ...c.data.weapons, for (final g in c.grants) ...g.weapons]}.map(l10n.compClassWeapon)),
      list({for (final (i, c) in classesOf.indexed) ...[if (i == 0) ...c.data.armor, for (final g in c.grants) ...g.armor]}.map(l10n.compClassArmor)),
      if (senses.darkvision case final v?) '${l10n.sheetSense('darkvision')} ${feet(v)}',
      if (senses.resistances.isNotEmpty) l10n.pdfResistances(list(senses.resistances.map((d) => title(d.code).toLowerCase()))),
    ].where((x) => x.isNotEmpty).map((x) => '${x[0].toUpperCase()}${x.substring(1)}.').join(' ');
    spells = PaperSpells(context, base, catalog, actions, f, cantrips: {for (final a in attacks) if (a.kind == AttackKind.cantrip) a.id: a});
  }

  final Character character;
  final CreationCatalog catalog;

  /// Nome del giocatore (profilo), vuoto se non c'è.
  final String player;

  late final String name, classes, background, species, alignment, proficiency, hitDice, coins, equipment, load, training;
  late final Map<String, String> story, numbers;
  late final Map<Ast, int> scores;
  late final SheetSkills skills;
  late final String Function(Abl) skillName;
  late final List<PaperWeapon> weapons;
  late final List<PaperItem> items;

  /// "Warlock" → "Magia del patto, Suppliche occulte".
  late final List<(String, String)> features;
  late final PaperSpells spells;
}
