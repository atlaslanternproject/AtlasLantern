// COMPENDIO — dati di DOTAZIONI e LINGUE come righe "etichetta: valore" (24/12/2026).
// - dotazione (OBJ029–035): categoria, prezzo, cambio e peso come ogni oggetto
//   (priceWeightFacts), poi il contenuto ("2 × Olio") con i nomi delle voci collegate;
// - lingua (LNG001–019): standard o rara e, per le standard, il risultato del d12
//   della tabella Lingue standard dell'SRD ("—" per il Comune).
// I nomi delle voci collegate arrivano da [nameOf]: se una voce non è visibile la salta.
// Solo lettura dei dati: niente regole qui.
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';
import '../domain/compendium_entry.dart';
import 'equipment_facts.dart';
import 'item_facts.dart';

/// Contenuto di una dotazione, es. "Zaino, Triboli, 2 × Olio".
String packContentsText(AppLocalizations l10n, CompendiumEntry e, EntryName nameOf) => [
      for (final c in (e.data['contents'] as List?) ?? const [])
        if (nameOf('${(c as Map)['id']}') case final name?)
          (c['count'] as num? ?? 1) == 1 ? name : l10n.compPackItem((c['count'] as num).toInt(), name),
    ].join(', ');

List<(String, String)> packFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats f, EntryName nameOf) {
  final contents = packContentsText(l10n, e, nameOf);
  return [
    (l10n.compItemCategoryLabel, l10n.compItemCategory('${e.data['category']}')),
    ...priceWeightFacts(l10n, e, f),
    if (contents.isNotEmpty) (l10n.compPackContents, contents),
  ];
}

List<(String, String)> languageFacts(AppLocalizations l10n, CompendiumEntry e) {
  final d = e.data;
  final roll = d['roll'] as Map?;
  return [
    (l10n.compLanguageRarityLabel, l10n.compLanguageRarity('${d['rarity']}')),
    if (d['rarity'] == 'standard')
      (
        l10n.compLanguageRoll,
        roll == null ? '—' : (roll['min'] == roll['max'] ? '${roll['min']}' : '${roll['min']}–${roll['max']}'),
      ),
  ];
}
