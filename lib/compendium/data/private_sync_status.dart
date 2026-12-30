// COMPENDIO — esito dell'ultimo controllo del pacchetto privato (30/12/2026). Prima gli errori
// erano nascosti: ora si tiene l'ultimo esito con il motivo, l'ora e il numero di voci, salvato
// sul dispositivo (PackStore, chiave [privateStatusKey]) e mostrato in Sviluppatore > Lista del
// gruppo (presentation/group/private_status_card.dart). Niente uid, username o email qui dentro.
// Se un errore finisce nel motivo sbagliato: guardare [classifyPrivateError].
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'pack_store.dart';

/// Chiave dell'esito nel PackStore (non inizia con "privato.": non è un pacchetto).
const String privateStatusKey = 'status.privato';

/// Motivo dell'esito. [never] = nessun controllo su questo dispositivo.
enum PrivateOutcome { never, success, notMember, permissionDenied, network, badHash, invalid, storageFull }

/// Errore con il motivo già scelto (impronta, controlli, scrittura).
class PrivateSyncError implements Exception {
  const PrivateSyncError(this.outcome);
  final PrivateOutcome outcome;
}

/// Motivo di un errore: permesso negato (Firestore "permission-denied", Storage "unauthorized"),
/// i nostri errori con il motivo, tutto il resto = rete.
PrivateOutcome classifyPrivateError(Object e) => switch (e) {
      PrivateSyncError(:final outcome) => outcome,
      FirebaseException(code: 'permission-denied' || 'unauthorized' || 'unauthenticated') => PrivateOutcome.permissionDenied,
      _ => PrivateOutcome.network,
    };

class PrivateSyncStatus {
  const PrivateSyncStatus(this.outcome, {this.at, this.entries = 0, this.packsChanged = false, this.filesChanged = false, this.skipped = false});

  final PrivateOutcome outcome;
  final DateTime? at;

  /// Voci private sul dispositivo dopo il controllo.
  final int entries;

  /// Pacchetti scritti o tolti: il compendio va ricaricato (non si salva).
  final bool packsChanged;

  /// Icone o mappe cambiate: vanno rimesse in memoria (non si salva).
  final bool filesChanged;

  /// Controllo saltato (fatto da poco): l'esito è quello salvato.
  final bool skipped;

  static const never = PrivateSyncStatus(PrivateOutcome.never);

  Map<String, Object?> toJson() => {'outcome': outcome.name, 'at': at?.millisecondsSinceEpoch, 'entries': entries};

  static PrivateSyncStatus fromJson(Map j) => PrivateSyncStatus(
        PrivateOutcome.values.where((o) => o.name == j['outcome']).firstOrNull ?? PrivateOutcome.never,
        at: j['at'] is int ? DateTime.fromMillisecondsSinceEpoch(j['at'] as int) : null,
        entries: (j['entries'] as num?)?.toInt() ?? 0,
      );
}

/// Esito salvato (never se manca o è rovinato).
Future<PrivateSyncStatus> readPrivateStatus(PackStore store) async {
  try {
    final s = await store.read(privateStatusKey);
    return s == null ? PrivateSyncStatus.never : PrivateSyncStatus.fromJson(jsonDecode(s) as Map);
  } catch (_) {
    return PrivateSyncStatus.never; // copia rovinata: come se non ci fosse
  }
}

Future<void> savePrivateStatus(PackStore store, PrivateSyncStatus s) async {
  try {
    await store.write(privateStatusKey, jsonEncode(s.toJson()));
  } catch (_) {} // memoria piena: l'esito resta solo in memoria
}
