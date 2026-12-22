// ELIMINAZIONE INTERROTTA — segno sul dispositivo (22/12/2026). Prima di cancellare il
// profilo, l'eliminazione dell'account scrive qui il codice dell'account; lo toglie appena
// l'account è cancellato. Se si ferma a metà (rete persa, app chiusa) il profilo non c'è
// più ma l'account sì: al rientro la pagina "Crea username" vede il segno e propone di
// FINIRE l'eliminazione invece di chiedere un nome nuovo (interrupted_deletion_card.dart;
// il provider è in ../providers/deletion_pending_provider.dart).
// Il segno resta anche dopo l'uscita (core/storage/device_wipe.dart, keepOnWipe): è solo
// un codice tecnico, nessun dato personale. Limite: su un altro dispositivo non c'è.
// Se il segno va chiamato in un altro modo: cambiare [deletionPendingKey].
import 'package:shared_preferences/shared_preferences.dart';

const deletionPendingKey = 'account_deletion_pending_uid';

class DeletionMarker {
  const DeletionMarker();

  Future<void> mark(String uid) async => (await SharedPreferences.getInstance()).setString(deletionPendingKey, uid);

  Future<String?> pendingUid() async => (await SharedPreferences.getInstance()).getString(deletionPendingKey);

  Future<void> clear() async => (await SharedPreferences.getInstance()).remove(deletionPendingKey);
}
