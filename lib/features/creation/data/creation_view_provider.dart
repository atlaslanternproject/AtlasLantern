// CREAZIONE — la bozza con le voci visibili e tutto ciò che se ne calcola (creation_view.dart),
// UNICA per i dieci passi, la Scheda veloce, il Casuale e i Pronti (30/12/2026).
// - creationReadyProvider: si sa chi guarda (ospite o account) e il compendio è caricato. Solo
//   allora si tolgono dalla bozza le voci che non si vedono più: prima, all'avvio, le voci
//   private mancano per un momento e si perderebbero le scelte.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../compendium/providers/compendium_providers.dart';
import '../../../compendium/providers/spell_action_providers.dart';
import '../../auth/providers/access_provider.dart';
import '../domain/creation_catalog.dart';
import '../domain/creation_draft.dart';
import '../domain/creation_prune.dart';
import '../domain/creation_view.dart';
import 'creation_draft_provider.dart';

/// Voci visibili più i dati di tiro degli incantesimi (31/12/2026): senza, non si saprebbe quali
/// trucchetti fanno danni e le suppliche che ne chiedono uno non comparirebbero.
final creationCatalogProvider = Provider<CreationCatalog>((ref) => CreationCatalog([
      ...?ref.watch(visibleCompendiumProvider).value,
      for (final a in ref.watch(spellActionsProvider).values) a.entry,
    ]));

final creationReadyProvider = Provider<bool>((ref) {
  final entries = ref.watch(visibleCompendiumProvider);
  return ref.watch(userChangesProvider).hasValue && !entries.isLoading && (entries.value?.isNotEmpty ?? false);
});

final creationViewProvider = Provider<CreationView>((ref) => CreationView(ref.watch(creationDraftProvider), ref.watch(creationCatalogProvider)));

/// Cambia la bozza e toglie le scelte rimaste senza la loro fonte.
void changeDraft(WidgetRef ref, CreationDraft Function(CreationDraft) change) {
  final catalog = ref.read(creationCatalogProvider);
  final ready = ref.read(creationReadyProvider);
  ref.read(creationDraftProvider.notifier).update((d) => ready ? pruneDraft(change(d), catalog) : change(d));
}
