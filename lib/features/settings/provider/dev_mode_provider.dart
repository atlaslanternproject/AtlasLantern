// Modalità sviluppatore (03/12/2026): si apre con 7 tocchi su "Team AtlasLantern"
// nei Crediti e SOLO se il server dice che è il proprietario (funzione
// devModeCheck, functions/src/dev_mode.js). Resta SOLO in memoria: al riavvio
// dell'app è spenta. Nessun dato salvato, nessuna regola Firestore coinvolta.
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DevModeState {
  const DevModeState({this.enabled = false, this.grid = false});

  /// true = il server ha confermato il proprietario.
  final bool enabled;

  /// true = griglia di controllo sopra tutta l'app (dev_grid_overlay.dart).
  final bool grid;
}

final devModeProvider = NotifierProvider<DevModeController, DevModeState>(DevModeController.new);

class DevModeController extends Notifier<DevModeState> {
  @override
  DevModeState build() => const DevModeState();

  void enable() => state = DevModeState(enabled: true, grid: state.grid);

  void disable() => state = const DevModeState();

  void setGrid(bool on) {
    if (state.enabled) state = DevModeState(enabled: true, grid: on);
  }
}
