// PERSONAGGI — collegamenti per le pagine (F5.2–F5.3, 22/12/2026).
// - characterRepositoryProvider: lettura e scrittura su Firestore;
// - deleteMyCharactersProvider: cancella tutti i personaggi dell'account entrato
//   (eliminazione dell'account), solo con le regole F5.2 pubblicate;
// - characterSaverProvider: salvataggi con avviso se non riescono (save_issue_store.dart);
// - currentUidProvider: l'account entrato (nei test si sostituisce);
// - characterListProvider: l'elenco dal vivo (vuoto senza accesso);
// - catalogLookupProvider: trova un oggetto della Biblioteca dal suo codice (anche bozze:
//   un oggetto già nell'inventario deve restare leggibile).
// Le azioni (crea, modifica, elimina, annulla) sono in character_actions.dart.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendium/providers/compendium_providers.dart';
import '../../auth/providers/access_provider.dart';
import '../data/character_repository.dart';
import '../data/character_saver.dart';
import '../data/save_issue_store.dart';
import '../domain/character_listing.dart';
import '../domain/item_stats.dart';

final characterRepositoryProvider =
    Provider<CharacterRepository>((ref) => CharacterRepository(FirebaseFirestore.instance));

final deleteMyCharactersProvider = Provider<Future<void> Function()>((ref) => () async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) await ref.read(characterRepositoryProvider).deleteAll(uid);
    });

/// Identificativo dell'account entrato; null se nessuno.
final currentUidProvider = Provider<String?>((ref) => ref.watch(userChangesProvider).value?.uid);

final characterListProvider = StreamProvider<CharacterListing>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(CharacterListing.empty);
  return ref.watch(characterRepositoryProvider).watchAll(uid);
});

final catalogLookupProvider = Provider<CatalogLookup>((ref) {
  final byId = ref.watch(compendiumProvider).value?.byId ?? const {};
  return (id) => byId[id];
});

final characterSaverProvider = Provider<CharacterSaver>((ref) {
  final repo = ref.watch(characterRepositoryProvider);
  String uid() => ref.read(currentUidProvider) ?? (throw StateError('nessun accesso'));
  return CharacterSaver(
    write: (id, fields) => repo.writeFields(uid(), id, fields),
    writeNew: (c) => repo.writeNew(uid(), c),
    report: (issue) => ref.read(saveIssuesProvider.notifier).add(issue),
  );
});
