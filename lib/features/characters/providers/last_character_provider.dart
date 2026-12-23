// PERSONAGGI — l'ultimo personaggio aperto in questa sessione (F5.5, 22/12/2026): il pop-up
// "Aggiungi all'inventario" della Biblioteca lo propone già scelto (così da "Aggiungi dalla
// Biblioteca" nella scheda si torna allo stesso personaggio). Non si salva: riaprendo
// l'app si sceglie di nuovo.
import 'package:flutter_riverpod/flutter_riverpod.dart';

final lastCharacterProvider = NotifierProvider<LastCharacterController, String?>(LastCharacterController.new);

class LastCharacterController extends Notifier<String?> {
  @override
  String? build() => null;

  void opened(String id) {
    if (state != id) state = id;
  }
}
