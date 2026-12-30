// PERSONAGGI — il personaggio ATTIVO: l'ultimo aperto o scelto (F5.5, 22/12/2026). La Biblioteca lo
// propone già scelto in "Aggiungi…" e la Mappa lo mostra in alto e nel suo profilo.
// Dal 31/12/2026 si ricorda su questo dispositivo (si cancella uscendo dall'account, come gli altri
// dati del dispositivo). [activeCharacterProvider]: se quello ricordato non c'è più, il primo.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/character.dart';
import 'character_providers.dart';

/// Chiave stabile sul dispositivo (non cambiarla).
const String lastCharacterKey = 'characters.last.v1';

final lastCharacterProvider = NotifierProvider<LastCharacterController, String?>(LastCharacterController.new);

class LastCharacterController extends Notifier<String?> {
  @override
  String? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final saved = (await SharedPreferences.getInstance()).getString(lastCharacterKey);
    // Se nel frattempo se n'è aperto uno, vince quello.
    if (saved != null && ref.mounted && state == null) state = saved;
  }

  void opened(String id) {
    if (state == id) return;
    state = id;
    SharedPreferences.getInstance().then((p) => p.setString(lastCharacterKey, id)).ignore();
  }
}

/// null = nessun personaggio, o elenco non ancora arrivato.
final activeCharacterProvider = Provider<Character?>((ref) {
  final all = ref.watch(characterListProvider).value?.characters ?? const <Character>[];
  final id = ref.watch(lastCharacterProvider);
  return all.where((c) => c.id == id).firstOrNull ?? all.firstOrNull;
});
