// COMPENDIO — provider (08/12/2026):
// - compendiumProvider: carica i pacchetti una volta (asset + salvati sul dispositivo)
//   e poi, solo nell'app installata, controlla gli aggiornamenti (max 1 al giorno);
//   con un accesso e la lista del gruppo pubblicata, anche il pacchetto privato;
// - visibleCompendiumProvider: voci approvate; in modalità sviluppatore anche le bozze;
//   OSPITE (nessun accesso, 22/12/2026): solo SRD approvate, il pacchetto privato rimasto
//   sul dispositivo si cancella e non si legge (ricerca, categorie, recenti, preferiti
//   partono tutti da qui);
// - compendiumSearchProvider: indice di ricerca IT + EN + alias + ID.
// - compendiumTextSearchProvider (28/12/2026, ricerca ovunque): ricerca dentro i testi, nella
//   lingua scelta; si prepara solo la prima volta che serve (i provider sono pigri), mai all'avvio.
// 30/12/2026: dopo il controllo del pacchetto privato, se i pacchetti sono cambiati il compendio
// si ricarica da solo (prima le voci arrivavano solo alla ricarica successiva della pagina); il
// nuovo giro trova l'ora salvata e non ricontrolla, quindi niente giri infiniti. Esito in
// privateStatusProvider (card in Sviluppatore > Lista del gruppo); "Controlla ora": checkPrivateNow.
// 24/12/2026: i dati di comportamento degli incantesimi (tipo spell_action) NON sono voci
// della Biblioteca: restano fuori da qui e si leggono con spellActionsProvider.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../core/config/feature_flags.dart';
import '../../features/settings/data/account_preferences_sync.dart';
import '../../features/settings/provider/dev_mode_provider.dart';
import '../data/compendium_repository.dart';
import '../data/pack_store.dart';
import '../data/pack_updater.dart';
import '../data/private_files.dart';
import '../data/private_pack.dart';
import '../domain/compendium_entry.dart';
import '../domain/search_index.dart';
import '../domain/text_search.dart';
import '../../rules/incantesimi/spell_action.dart' show spellActionType;

final packStoreProvider = Provider<PackStore>((ref) => PrefsPackStore());

/// Da dove arriva il pacchetto privato (finto nei test).
final privateSourceProvider = Provider<PrivateSource>((ref) => FirebasePrivateSource());

/// Esito dell'ultimo controllo del pacchetto privato (in memoria; salvato anche sul dispositivo).
class PrivateStatusNotifier extends Notifier<PrivateSyncStatus> {
  @override
  PrivateSyncStatus build() => PrivateSyncStatus.never;

  void set(PrivateSyncStatus s) => state = s;
}

final privateStatusProvider = NotifierProvider<PrivateStatusNotifier, PrivateSyncStatus>(PrivateStatusNotifier.new);

Set<String> _publicIds(CompendiumData d) => {for (final p in d.packs) if (p.source != EntrySource.privato) ...p.entries.map((e) => e.id)};

final compendiumProvider = FutureProvider<CompendiumData>((ref) async {
  final store = ref.watch(packStoreProvider);
  final uid = ref.watch(preferencesUidProvider);
  if (uid == null) await forgetPrivatePacks(store);
  final data = await CompendiumRepository(
    loadAsset: rootBundle.loadString,
    store: store,
    includePrivate: uid != null,
  ).load();
  // Immagini private (29/12/2026): in memoria solo per chi ha fatto l'accesso (private_files.dart).
  await loadPrivateFiles(store, include: uid != null);
  if (!kIsWeb) {
    // Non blocca: i pacchetti nuovi si usano dal prossimo avvio.
    PackUpdater(
      store: store,
      fetch: _fetch,
      knownIds: {for (final p in data.packs) if (p.source != EntrySource.privato) ...p.entries.map((e) => e.id)},
    ).check(data.versions);
  }
  if (FeatureFlags.groupListPublished && uid != null) {
    PrivatePackSync(store: store, source: ref.read(privateSourceProvider), knownIds: _publicIds(data)).check(uid).then((r) {
      if (!ref.mounted) return;
      ref.read(privateStatusProvider.notifier).set(r);
      // Pacchetti nuovi o tolti: il compendio si ricarica da solo (anche le immagini).
      if (r.packsChanged) {
        ref.invalidateSelf();
      } else if (r.filesChanged) {
        loadPrivateFiles(store, include: true); // icone e mappe nuove subito in memoria
      }
    });
  }
  return data;
});

Future<List<int>> _fetch(Uri url) async {
  final r = await http.get(url).timeout(const Duration(seconds: 20));
  if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
  return r.bodyBytes;
}

final visibleCompendiumProvider = Provider<AsyncValue<List<CompendiumEntry>>>((ref) {
  final guest = ref.watch(preferencesUidProvider) == null;
  final drafts = !guest && ref.watch(devModeProvider).enabled;
  return ref.watch(compendiumProvider).whenData((d) => [
        for (final e in guest ? d.guestVisible : d.visible(includeDrafts: drafts))
          if (e.type != spellActionType) e,
      ]);
});

final compendiumSearchProvider = Provider<SearchIndex?>((ref) {
  final entries = ref.watch(visibleCompendiumProvider).value;
  return entries == null ? null : SearchIndex(entries);
});

final compendiumTextSearchProvider = Provider.family<TextSearchIndex?, String>((ref, lang) {
  final entries = ref.watch(visibleCompendiumProvider).value;
  if (entries == null) return null;
  final byId = {for (final e in entries) e.id: e};
  return TextSearchIndex(entries, lang, nameOf: (id) => byId[id]?.displayName(lang));
});

/// "Controlla ora" (30/12/2026) e lista del gruppo cambiata: controllo del pacchetto privato
/// senza il limite di un giorno; se i pacchetti cambiano il compendio si ricarica.
Future<PrivateSyncStatus> checkPrivateNow(WidgetRef ref) async {
  final uid = ref.read(preferencesUidProvider);
  if (!FeatureFlags.groupListPublished || uid == null) return PrivateSyncStatus.never;
  final store = ref.read(packStoreProvider);
  final data = await ref.read(compendiumProvider.future);
  final r = await PrivatePackSync(store: store, source: ref.read(privateSourceProvider), knownIds: _publicIds(data)).check(uid, force: true);
  ref.read(privateStatusProvider.notifier).set(r);
  if (r.packsChanged) {
    ref.invalidate(compendiumProvider);
  } else if (r.filesChanged) {
    await loadPrivateFiles(store, include: true);
  }
  return r;
}
