// PERSONAGGI — stato di gioco nella scheda (31/12/2026).
// - gameStateProvider: acceso? L'interruttore è UNO solo, FeatureFlags.gameStatePublished; qui passa da
//   un provider perché le prove possano accenderlo;
// - lastPlayProvider: l'ultima cosa segnata (danni, slot, condizione…), per la riga "Annulla" sotto la
//   testata. Vive solo finché l'app è aperta.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/feature_flags.dart';
import '../domain/character.dart';

final gameStateProvider = Provider<bool>((ref) => FeatureFlags.gameStatePublished);

typedef LastPlay = ({String label, Character before, Character after});

final lastPlayProvider = NotifierProvider<LastPlayNotifier, LastPlay?>(LastPlayNotifier.new);

class LastPlayNotifier extends Notifier<LastPlay?> {
  @override
  LastPlay? build() => null;

  void put(LastPlay? value) => state = value;
}
