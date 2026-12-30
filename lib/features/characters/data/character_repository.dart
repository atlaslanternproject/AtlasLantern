// PERSONAGGI — lettura e scrittura su Firestore (F5.2, 22/12/2026).
// Percorso: players/{uid}/characters/{id} (regole in firestore.rules, "F5.2").
// - Si scrivono SOLO i campi cambiati (character_changes.dart) + updatedAt dal server:
//   monete e quantità come incremento, cancellazioni come FieldValue.delete().
// - Senza connessione le scritture restano nella copia sul dispositivo
//   (core/firebase/firestore_offline.dart) e partono da sole dopo: il Future finisce
//   solo quando il server risponde, quindi l'interfaccia NON lo aspetta
//   (ci pensa character_saver.dart).
// - watchAll (F5.3): l'elenco dal vivo (anche dalla copia sul dispositivo, senza rete);
//   se trova avanzi di due dispositivi li pulisce (repairIfNeeded). delete: un personaggio.
// - deleteAll legge dal SERVER (mai dalla copia): senza rete si ferma con un errore.
// Funziona solo con le regole F5.2 pubblicate (FeatureFlags.characterRulesPublished).
import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/character.dart';
import '../domain/character_changes.dart';
import '../domain/character_codec.dart';
import '../domain/character_listing.dart';
import '../domain/character_repair.dart';

class CharacterRepository {
  CharacterRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('players').doc(uid).collection('characters');

  /// Identificativo per un personaggio nuovo (scelto sul dispositivo, anche senza rete).
  String newId(String uid) => _col(uid).doc().id;

  /// Scrive un personaggio nuovo per intero.
  Future<void> writeNew(String uid, Character c) => _col(uid).doc(c.id).set({
        ...encodeCharacter(c),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Il server ha davvero il personaggio [id]? Aspetta prima le scritture in attesa su questo
  /// dispositivo (senza rete aspetta la rete). Serve alla bozza della creazione (creation_save.dart).
  Future<bool> isOnServer(String uid, String id) async {
    await _db.waitForPendingWrites();
    return (await _col(uid).doc(id).get(const GetOptions(source: Source.server))).exists;
  }

  /// Scrive solo i campi [fields] (da changedFields, undoPlan o repairFields).
  Future<void> writeFields(String uid, String id, Map<String, Object?> fields) =>
      _col(uid).doc(id).update({
        for (final e in fields.entries) e.key: toFirestoreValue(e.value),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Pulisce gli avanzi di due dispositivi (character_repair.dart), se ce ne sono.
  Future<void> repairIfNeeded(String uid, String id, Json raw) async {
    final fields = repairFields(raw);
    if (fields.isNotEmpty) await writeFields(uid, id, fields);
  }

  /// I personaggi dell'account [uid], aggiornati a ogni modifica (anche di un altro dispositivo).
  Stream<CharacterListing> watchAll(String uid) => _col(uid).snapshots().map((snap) {
        final newer = <String>{};
        final list = [
          for (final d in snap.docs) decodeCharacter(d.id, d.data()),
        ];
        for (final d in snap.docs) {
          if (isNewerSchema(d.data())) {
            newer.add(d.id);
          } else {
            // Niente attesa: senza rete parte dopo da sola. Una sola volta: la copia locale
            // si aggiorna subito e la prossima lettura non trova più avanzi.
            repairIfNeeded(uid, d.id, d.data()).ignore();
          }
        }
        return CharacterListing(list, newer: newer);
      });

  /// Cancella il personaggio [id] (senza rete parte dopo da sola).
  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();

  /// Tutti i personaggi così come sono salvati (per "Esporta i miei dati").
  Future<List<Json>> exportAll(String uid) async => [
        for (final d in (await _col(uid).get()).docs) {'id': d.id, ...d.data()},
      ];

  /// Cancella tutti i personaggi (eliminazione dell'account). Solo con la rete.
  Future<void> deleteAll(String uid) async {
    final snap = await _col(uid).get(const GetOptions(source: Source.server));
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }
}

/// Segnaposto dell'app → valore di Firestore.
Object? toFirestoreValue(Object? v) => switch (v) {
      FieldDelete() => FieldValue.delete(),
      FieldIncrement(:final by) => FieldValue.increment(by),
      _ => v,
    };
