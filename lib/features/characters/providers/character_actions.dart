// PERSONAGGI — le azioni delle pagine sui personaggi (F5.3, 22/12/2026).
// Tutte "senza aspettare": la copia di Firestore sul dispositivo mostra subito il
// risultato e il salvataggio online parte appena c'è la rete (character_saver.dart).
// - create: un personaggio nuovo (null se ce ne sono già 20);
// - update: salva il passaggio prima → dopo (solo i campi cambiati);
// - delete: elimina un personaggio;
// - undo: "Annulla" dell'ultima azione, senza toccare ciò che è arrivato nel frattempo
//   da un altro dispositivo (character_undo.dart); false = annullato solo in parte.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/portrait_outbox.dart';
import '../domain/character.dart';
import '../domain/character_undo.dart';
import 'character_providers.dart';
import 'portrait_providers.dart';

final characterActionsProvider = Provider<CharacterActions>(CharacterActions.new);

class CharacterActions {
  CharacterActions(this._ref);

  final Ref _ref;

  /// Crea un personaggio con [base]; restituisce il suo identificativo, o null se non c'è posto.
  String? create(CharacterBase base) {
    final uid = _ref.read(currentUidProvider);
    final listing = _ref.read(characterListProvider).value;
    if (uid == null || listing == null || !listing.canCreate) return null;
    final c = Character(id: _ref.read(characterRepositoryProvider).newId(uid), base: base);
    _ref.read(characterSaverProvider).create(c).ignore();
    return c.id;
  }

  /// Salva la modifica [before] → [after].
  void update(Character before, Character after) {
    if (identical(before, after)) return;
    _ref.read(characterSaverProvider).save(before, after).ignore();
  }

  /// Elimina il personaggio [id].
  void delete(String id) {
    final uid = _ref.read(currentUidProvider);
    if (uid == null) return;
    _ref.read(characterRepositoryProvider).delete(uid, id).catchError((Object _) {});
    // Anche il suo ritratto (senza rete resta in attesa e riprova alla prossima apertura).
    if (_ref.read(portraitsEnabledProvider)) _ref.read(portraitOutboxProvider.notifier).put(id, null).ignore();
  }

  /// Annulla l'azione [before] → [after]; false se una parte era già cambiata altrove.
  bool undo(Character before, Character after) {
    final current = _ref.read(characterListProvider).value?.byId(after.id) ?? after;
    final plan = undoPlan(before: before, after: after, current: current);
    final next = applyToCharacter(current, plan.fields);
    _ref.read(characterSaverProvider).send(current, next, plan.fields).ignore();
    return plan.skipped.isEmpty;
  }
}
