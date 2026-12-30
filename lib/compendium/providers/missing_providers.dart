// COMPENDIO — dati della pagina "Cosa manca" (29/12/2026, Parte 9, Modalità sviluppatore):
// il controllo del "100%" (domain/completeness.dart) su tutte le voci caricate e le regole
// senza schermata (domain/rules_usage.dart).
// L'icona conta se c'è il file scuro E quello chiaro negli asset, oppure tra le immagini private.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/icons/item_icon.dart';
import '../../core/widgets/icons/private_pictures.dart';
import '../../core/widgets/icons/spell_icon.dart';
import '../domain/compendium_entry.dart';
import '../domain/completeness.dart';
import '../domain/entry_icon_ref.dart';
import '../domain/rules_usage.dart';
import 'compendium_providers.dart';

/// Elenco degli asset dell'app (una lettura sola).
final assetListProvider = FutureProvider<Set<String>>(
    (ref) async => (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet());

/// Regola → usata da una schermata.
final rulesUsageProvider =
    FutureProvider<Map<String, bool>>((ref) async => parseRulesUsage(await rootBundle.loadString(rulesUsageAsset)));

/// true se l'icona di [e] c'è davvero, scura e chiara (mai quella di riserva).
bool Function(CompendiumEntry) iconCheck(Set<String> assets) => (e) {
      final r = entryIconRef(e);
      if (r.kind == EntryIconKind.damage) return true; // simbolo disegnato
      bool has(String path) => assets.contains(path) || PrivatePictures.of(PrivatePictures.nameForAsset(path)) != null;
      final paths = r.kind == EntryIconKind.spell
          ? [spellIconAsset(r.id), spellIconAsset(r.id, light: true)]
          : [itemIconAsset(r.id), itemIconAsset(r.id, light: true)];
      return paths.every(has);
    };

final missingReportProvider = FutureProvider<CompletenessReport>((ref) async {
  final assets = await ref.watch(assetListProvider.future);
  // Tutte le voci caricate (bozze, dati di tiro e, per chi è nel gruppo, private): la pagina è
  // solo per sviluppatori. Voci come sono nei pacchetti, SENZA i nomi in più del privato (servono
  // solo a cercare: con quelli le voci pubbliche sembrerebbero senza collegamenti).
  final packs = ref.watch(compendiumProvider).value?.packs ?? const [];
  final all = [for (final p in packs) ...p.entries];
  return checkCompleteness(all, hasIcon: iconCheck(assets));
});
