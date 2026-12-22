// ELIMINAZIONE INTERROTTA — provider del segno sul dispositivo (22/12/2026, spiegazione in
// ../data/deletion_marker.dart). Se "Completa l'eliminazione" compare quando non dovrebbe:
// controllare il confronto tra l'account attuale e il codice salvato, qui sotto.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/deletion_marker.dart';
import 'access_provider.dart';

final deletionMarkerProvider = Provider<DeletionMarker>((ref) => const DeletionMarker());

/// Vero se l'account con cui si è entrati ha un'eliminazione rimasta a metà su questo
/// dispositivo. Si ricalcola cambiando account (o con ref.invalidate dopo "Tengo l'account").
final deletionPendingProvider = FutureProvider.autoDispose<bool>((ref) async {
  final uid = ref.watch(userChangesProvider.select((u) => u.value?.uid));
  if (uid == null) return false;
  return await ref.watch(deletionMarkerProvider).pendingUid() == uid;
});
