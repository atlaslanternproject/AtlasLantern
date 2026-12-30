// PERSONAGGI — quelli a cui si può aggiungere qualcosa dalla Biblioteca (31/12/2026): lo stesso
// elenco per oggetti, incantesimi e talenti. Aspetta l'elenco se nessuna pagina l'ha ancora letto
// (es. Taverna mai aperta). Vuoto = nessun personaggio, o elenco non arrivato.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/character.dart';
import '../../domain/character_listing.dart';
import '../../providers/character_providers.dart';
import '../../providers/last_character_provider.dart';

Future<List<Character>> editableCharacters(WidgetRef ref) async {
  CharacterListing? listing;
  try {
    listing = ref.read(characterListProvider).value ?? await ref.read(characterListProvider.future).timeout(const Duration(seconds: 5));
  } catch (_) {
    listing = null;
  }
  return [
    for (final c in listing?.characters ?? const <Character>[])
      if (listing!.canEdit(c.id)) c,
  ];
}

/// Quello proposto: l'ultimo aperto, altrimenti il primo.
String proposedCharacter(WidgetRef ref, List<Character> characters) {
  final last = ref.read(lastCharacterProvider);
  return characters.any((c) => c.id == last) ? last! : characters.first.id;
}
