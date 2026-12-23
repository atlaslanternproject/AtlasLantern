// COMPENDIO — dati di STRUMENTI, ARMI e ARMATURE come righe "etichetta: valore"
// (23/12/2026). Prezzo, cambio e peso sono quelli degli oggetti (priceWeightFacts).
// - strumento: tipo, caratteristica, CD di Utilizzo, cosa si fabbrica, variante di;
// - arma: tipo (semplice/da guerra, mischia/distanza), danni, danni a due mani
//   (Versatile), proprietà, gittata (m o ft da AtlasFormats), munizioni, padronanza;
// - armatura e scudo: tipo, CA, Forza richiesta, Furtività, tempi per indossare e togliere.
// I nomi delle voci collegate (proprietà, munizioni, oggetti fabbricabili) arrivano da
// [nameOf]: se una voce non è visibile (es. bozza per un ospite) la riga la salta.
// Solo lettura dei dati: i calcoli (CA, attacco…) stanno in lib/rules/.
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';
import '../domain/compendium_entry.dart';
import 'item_facts.dart';

/// Nome di una voce dal suo ID, o null se non è nella Biblioteca visibile.
typedef EntryName = String? Function(String id);

String _names(List? ids, EntryName nameOf) =>
    [for (final id in ids ?? const []) ?nameOf('$id')].join(', ');

String _minutes(AppLocalizations l10n, num? m) =>
    m == null || m == 0 ? l10n.compArmorUtilizeAction : l10n.compItemMinutes(m.toInt());

List<(String, String)> toolFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats f, EntryName nameOf) {
  final d = e.data;
  final crafts = _names(d['crafts'] as List?, nameOf);
  return [
    (l10n.compToolKindLabel, l10n.compToolKind('${d['toolKind']}')),
    if (d['variantOf'] is String) (l10n.compToolVariantOf, l10n.compToolGroup(d['variantOf'] as String)),
    (l10n.compTypeName('ability'), l10n.ruleAbilityName('${d['ability']}')),
    (l10n.compToolUtilizeDc, ((d['utilizeDc'] as List?) ?? const []).join(', ')),
    if (crafts.isNotEmpty) (l10n.compToolCrafts, crafts),
    ...priceWeightFacts(l10n, e, f),
  ];
}

List<(String, String)> weaponFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats f, EntryName nameOf) {
  final d = e.data;
  final dmg = (d['damage'] as Map?) ?? const {};
  final type = nameOf('${dmg['type']}') ?? '';
  final range = d['range'] as Map?;
  final props = _names(d['properties'] as List?, nameOf);
  final ammo = d['ammo'] is String ? nameOf(d['ammo'] as String) : null;
  final mastery = d['mastery'] is String ? nameOf(d['mastery'] as String) : null;
  return [
    (l10n.compWeaponGroupLabel, l10n.compWeaponGroup('${d['weaponCategory']}_${d['attackKind']}')),
    (l10n.compWeaponDamage, type.isEmpty ? '${dmg['dice']}' : l10n.compWeaponDamageValue('${dmg['dice']}', type)),
    if (d['versatile'] is String) (l10n.compWeaponVersatile, d['versatile'] as String),
    (l10n.compWeaponProperties, props.isEmpty ? '—' : props),
    if (range != null)
      (
        l10n.compWeaponRange,
        l10n.compWeaponRangeValue(
            f.length((range['normalFt'] as num).toDouble()), f.length((range['longFt'] as num).toDouble())),
      ),
    if (ammo != null) (l10n.compWeaponAmmo, ammo),
    if (mastery != null) (l10n.compWeaponMastery, mastery),
    ...priceWeightFacts(l10n, e, f),
  ];
}

List<(String, String)> armorFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats f) {
  final d = e.data;
  final base = (d['acBase'] as num?)?.toInt() ?? 0;
  final dexMax = (d['dexMax'] as num?)?.toInt();
  final ac = d['acBonus'] is num
      ? '+${d['acBonus']}'
      : d['addDex'] != true
          ? '$base'
          : dexMax == null
              ? l10n.compArmorAcDex(base)
              : l10n.compArmorAcDexMax(base, dexMax);
  return [
    (l10n.compArmorGroupLabel, l10n.compArmorGroup('${d['armorCategory']}')),
    (l10n.compArmorClass, ac),
    (l10n.compArmorStrength, d['strengthMin'] is num ? '${d['strengthMin']}' : '—'),
    (l10n.compArmorStealth, d['stealthDisadvantage'] == true ? l10n.compArmorDisadvantage : '—'),
    (l10n.compArmorDon, _minutes(l10n, d['donMinutes'] as num?)),
    (l10n.compArmorDoff, _minutes(l10n, d['doffMinutes'] as num?)),
    ...priceWeightFacts(l10n, e, f),
  ];
}
