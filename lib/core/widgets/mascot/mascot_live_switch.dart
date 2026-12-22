// Interruttore SPERIMENTALE di palpebre e bocca di Lucien (Q11-2). Resta solo in
// memoria (come la modalità sviluppatore): al riavvio è spento. Lo cambia la
// pagina Sviluppatore; lo legge AtlasMascot.
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mascotLiveFaceProvider = NotifierProvider<MascotLiveFace, bool>(MascotLiveFace.new);

class MascotLiveFace extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool on) => state = on;
}
