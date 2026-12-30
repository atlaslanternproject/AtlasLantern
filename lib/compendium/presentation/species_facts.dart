// COMPENDIO — dati di una SPECIE come righe "etichetta: valore" (24/12/2026): tipo di
// creatura, taglia (anche a scelta), velocità, poi una riga per tratto, scurovisione compresa
// (livello in cui arriva, usi e recupero, voci collegate: incantesimi, condizioni, danni, abilità,
// talenti; "vedi il testo" se il tratto non ha numeri)
// e una per opzione della scelta interna (discendenza, lignaggio, retaggio).
// Solo lettura: i numeri vengono dalle regole REG060–064 (lib/rules/specie/), i nomi delle voci
// collegate dal compendio ([nameOf]: se una voce non è visibile resta il codice).
// Se una riga è sbagliata: guardare prima i dati in tool/compendium/source/species/.
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../rules/rules.dart';
import '../domain/compendium_entry.dart';
import 'equipment_facts.dart';

List<(String, String)> speciesFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats formats, EntryName nameOf) {
  final s = SpeciesData.fromData(e.data);
  if (s == null) return const [];
  String names(Object? ids) => ((ids as List?) ?? const []).map((id) => nameOf('$id') ?? '$id').join(', ');
  String feet(Object? n) => formats.length((n as num).toDouble());
  String uses(SpeciesUses u) => [
        if (u.uses == 0) l10n.compSpeciesUsesPb else if (u.uses != null) l10n.compSpeciesUses(u.uses!),
        if (u.limited) l10n.compSpeciesRecharge(u.recharge.name),
      ].join(', ');
  String spells(Map<int, List<String>> m) =>
      [for (final k in (m.keys.toList()..sort())) l10n.compSpeciesSpellsAt(k, names(m[k]))].join('; ');

  /// Dettagli comuni a tratti e opzioni, nell'ordine in cui si leggono al tavolo.
  List<String> details(Map d, SpeciesUses u, {bool freeCast = false}) => [
        if (d['action'] != null) l10n.compSpeciesAction('${d['action']}'),
        if (d['damage'] == 'choice') l10n.compSpeciesDamageChoice else if (d['damage'] != null) names([d['damage']]),
        if (d['dice'] != null) '${d['dice']}',
        if (d['ability'] != null) l10n.compSpeciesPlusMod(names([d['ability']])),
        if (d['save'] != null && d['dcAbility'] != null) l10n.compSpeciesSaveDc(names([d['save']]), names([d['dcAbility']])),
        if (d['dice'] != null && d['save'] != null) l10n.compSpeciesDiceGrow,
        if (d['resist'] == 'choice') l10n.compSpeciesResistChoice else if (d['resist'] != null) l10n.compSpeciesResist(names(d['resist'] is List ? d['resist'] as List : [d['resist']])),
        // 29/12/2026: un tratto con più forme a scelta (i dettagli restano nel testo della voce).
        if (d['forms'] case final List f when f.isNotEmpty) l10n.compSpeciesForms(f.length),
        if (d['range'] != null) feet(d['range']),
        if (d['tremorsense'] != null) l10n.compSpeciesTremorsense(feet(d['tremorsense'])),
        if (d['size'] != null) l10n.compSpeciesSizeTo(l10n.characterSize('${d['size']}')),
        if (d['speedBonus'] != null) l10n.compSpeciesSpeedBonus(feet(d['speedBonus'])),
        if (d['carrySizeUp'] != null) l10n.compSpeciesCarryUp,
        if (d['hpPerLevel'] case final num hp) l10n.compSpeciesHpPerLevel(hp.toInt()),
        if (d['speed'] != null) l10n.compSpeciesSpeedValue(feet(d['speed'])),
        if (d['darkvision'] != null) l10n.compSpeciesDarkvisionValue(feet(d['darkvision'])),
        if (d['conditions'] != null) l10n.compSpeciesConditions(names(d['conditions'])),
        if (d['saves'] != null) l10n.compSpeciesSaves(names(d['saves'])),
        if (d['skills'] case final List sk) sk.isEmpty ? l10n.compSpeciesAnySkill : l10n.compSpeciesSkillChoice(names(sk)),
        if (d['feat'] case final Map f) l10n.compSpeciesFeat(l10n.compFeatCategory('${f['category']}'), names([f['recommended']])),
        if (d['rule'] != null) l10n.compSpeciesRule(names([d['rule']])),
        if (d['spells'] != null) spells(SpeciesOption('', u, d).spells),
        if (u.limited) freeCast ? l10n.compSpeciesFreeCast(uses(u)) : uses(u),
      ];

  return [
    (l10n.compSpeciesCreatureTypeLabel, l10n.compSpeciesCreatureType('${e.data['creatureType']}')),
    (
      l10n.characterFormSize,
      speciesSizeIsChoice(s)
          ? l10n.compSpeciesSizeChoice(s.sizes.map((z) => l10n.characterSize(z.name)).join(l10n.compSpeciesOr))
          : l10n.characterSize(s.sizes.single.name),
    ),
    (l10n.compSpeciesSpeedLabel, feet(s.speed)),
    for (final t in s.traits)
      (
        speciesTraitLabel(l10n, t),
        [
          if (t.level > 1) l10n.compSpeciesFromLevel(t.level),
          ...details(t.raw, t.uses, freeCast: t.code == s.choiceTrait && s.options.any((o) => o.spells.isNotEmpty)),
        ].join(' · ').ifEmpty(l10n.compSpeciesSeeText),
      ),
    if (s.spellAbility.isNotEmpty) (l10n.compSpeciesSpellAbility, l10n.compSpeciesAnyOf(names(s.spellAbility))),
    for (final o in s.options) (l10n.speciesOptionName(o.code), details(o.raw, o.uses).join(' · ').ifEmpty(l10n.compSpeciesSeeText)),
  ];
}

extension on String {
  /// Tratti senza numeri (es. Trance): "vedi il testo" invece di una riga vuota.
  String ifEmpty(String other) => isEmpty ? other : this;
}

/// Nome del tratto nella lingua dell'app (traduzioni speciesTraitName).
String speciesTraitLabel(AppLocalizations l10n, SpeciesTrait t) => l10n.speciesTraitName(t.code);
