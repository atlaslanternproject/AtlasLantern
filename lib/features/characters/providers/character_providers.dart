// PERSONAGGI — collegamenti per le pagine (F5.2, 22/12/2026).
// - characterRepositoryProvider: lettura e scrittura su Firestore;
// - deleteMyCharactersProvider: cancella tutti i personaggi dell'account entrato
//   (eliminazione dell'account), solo con le regole F5.2 pubblicate;
// - characterSaverProvider: salvataggi con avviso se non riescono (save_issue_store.dart).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/character_repository.dart';
import '../data/character_saver.dart';
import '../data/save_issue_store.dart';

final characterRepositoryProvider =
    Provider<CharacterRepository>((ref) => CharacterRepository(FirebaseFirestore.instance));

final deleteMyCharactersProvider = Provider<Future<void> Function()>((ref) => () async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) await ref.read(characterRepositoryProvider).deleteAll(uid);
    });

final characterSaverProvider = Provider<CharacterSaver>((ref) {
  final repo = ref.watch(characterRepositoryProvider);
  return CharacterSaver(
    write: (id, fields) async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw StateError('nessun accesso');
      await repo.writeFields(uid, id, fields);
    },
    report: (issue) => ref.read(saveIssuesProvider.notifier).add(issue),
  );
});
