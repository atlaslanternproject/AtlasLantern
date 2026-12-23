// OSPITE (Biblioteca per gli ospiti, 22/12/2026): true = nessun accesso fatto.
// L'ospite vede solo la Biblioteca in sola lettura (access_rules.dart: isGuestRoute);
// tutto ciò che si salva (preferiti, inventario, aperti di recente, traguardi) chiede
// l'accesso (sign_in_prompt.dart) o non si registra. I contenuti li filtra
// compendium_providers.dart (solo SRD approvati).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../access/access_rules.dart';
import 'access_provider.dart';

final isGuestProvider = Provider<bool>((ref) => ref.watch(accessStatusProvider) == AccessStatus.signedOut);
