// Discord collegato? Lo dice il server con l'attributo "discord: true" nel token
// dell'utente (functions/src/discord.js). Si rilegge a ogni cambio dell'utente.
// Finché le funzioni non sono pubblicate è sempre false.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/feature_flags.dart';
import 'access_provider.dart';

final discordLinkedProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(userChangesProvider).value;
  if (user == null || !FeatureFlags.serverFunctionsPublished) return false;
  final token = await user.getIdTokenResult();
  return token.claims?['discord'] == true;
});
