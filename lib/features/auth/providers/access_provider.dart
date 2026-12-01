// Stato di accesso dell'app, calcolato in un solo posto e tenuto aggiornato.
// - userChangesProvider: l'utente Firebase (si aggiorna da solo).
// - hasProfileProvider: il profilo esiste? (UN ascolto su Firestore, non una lettura per pagina).
// - accessStatusProvider: lo stato usato dal router (vedi access/access_rules.dart).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/providers/user_provider.dart';
import '../access/access_rules.dart';
import 'auth_provider.dart';

final userChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).userChanges;
});

final hasProfileProvider = StreamProvider<bool>((ref) {
  // Si riascolta solo se cambia l'utente (uid), non a ogni aggiornamento del token.
  final uid = ref.watch(userChangesProvider.select((user) => user.value?.uid));
  if (uid == null) return Stream.value(false);
  return ref.watch(userRepositoryProvider).watchHasProfile(uid);
});

final accessStatusProvider = Provider<AccessStatus>((ref) {
  final userAsync = ref.watch(userChangesProvider);
  if (userAsync.hasError) return AccessStatus.signedOut;
  if (!userAsync.hasValue) return AccessStatus.loading;
  final user = userAsync.value;
  if (user == null) return AccessStatus.signedOut;

  final profileAsync = ref.watch(hasProfileProvider);
  if (profileAsync.hasError) {
    // Solo il tipo di errore nei log: niente email né codici utente.
    debugPrint('Profilo non leggibile: ${profileAsync.error.runtimeType}');
    return AccessStatus.loading;
  }
  // isLoading: anche quando c'è ancora il valore del vecchio utente (cambio account).
  if (profileAsync.isLoading || !profileAsync.hasValue) {
    return AccessStatus.loading;
  }

  return decideAccess(
    signedIn: true,
    emailVerified: user.emailVerified,
    hasProfile: profileAsync.value!,
  );
});
