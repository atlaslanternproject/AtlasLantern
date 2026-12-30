// SCHEDA — le voci della Biblioteca che la scheda legge (30/12/2026): le stesse della creazione
// (creationCatalogProvider: solo le voci visibili). sheetReadyProvider: il compendio è caricato;
// prima la scheda aspetta, così non dice "non è nella Biblioteca" di voci ancora in arrivo.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../compendium/providers/compendium_providers.dart';
import '../../creation/data/creation_view_provider.dart';
import '../../creation/domain/creation_catalog.dart';

final sheetCatalogProvider = Provider<CreationCatalog>((ref) => ref.watch(creationCatalogProvider));

final sheetReadyProvider = Provider<bool>((ref) {
  final entries = ref.watch(visibleCompendiumProvider);
  return !entries.isLoading && entries.hasValue;
});
