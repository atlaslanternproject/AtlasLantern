// Dati dell'account per le pagine Account e Profilo: username dal profilo
// (players/{uid}, leggibile solo dal proprietario: nessuna regola nuova).
// L'utente Firebase (email, metodi di accesso, date) arriva da userChangesProvider.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/feature_flags.dart';
import '../../auth/providers/access_provider.dart';
import '../../profile/providers/user_provider.dart';

/// Username del giocatore (null se non c'è ancora o se manca l'accesso).
final usernameProvider = FutureProvider<String?>((ref) async {
  final uid = ref.watch(userChangesProvider.select((u) => u.value?.uid));
  if (uid == null) return null;
  return ref.watch(userRepositoryProvider).getUsernameFromUid(uid: uid);
});

/// Biografia del giocatore ('' se non c'è). Letta solo con le regole V2 pubblicate.
final bioProvider = FutureProvider<String>((ref) async {
  final uid = ref.watch(userChangesProvider.select((u) => u.value?.uid));
  if (uid == null || !FeatureFlags.accountRulesV2Published) return '';
  return ref.watch(profileDetailsRepositoryProvider).readBio(uid);
});
