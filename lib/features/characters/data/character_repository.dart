// PERSONAGGI — lettura e scrittura su Firestore (F5.2, 22/12/2026).
// Percorso: players/{uid}/characters/{id} (regole in firestore.rules, "F5.2").
// - Si scrivono SOLO i campi cambiati (character_changes.dart) + updatedAt dal server:
//   monete e quantità come incremento, cancellazioni come FieldValue.delete().
// - Senza connessione le scritture restano nella copia sul dispositivo
//   (core/firebase/firestore_offline.dart) e partono da sole dopo: il Future finisce
//   solo quando il server risponde, quindi l'interfaccia NON lo aspetta
//   (ci pensa character_saver.dart).
// - deleteAll legge dal SERVER (mai dalla copia): senza rete si ferma con un errore.
// Funziona solo con le regole F5.2 pubblicate (FeatureFlags.characterRulesPublished).
import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/character.dart';
import '../domain/character_changes.dart';
import '../domain/character_codec.dart';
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
