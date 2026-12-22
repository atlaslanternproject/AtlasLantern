// PERSONAGGI — l'elenco dei personaggi dell'account come lo legge la pagina (F5.3, 22/12/2026).
// In ordine di nome (senza maiuscole e accenti). [newer] = personaggi salvati da una
// versione PIÙ NUOVA dell'app (character_codec.dart, isNewerSchema): si vedono ma non si
// modificano, così questa versione non rovina campi che non conosce.
// [canCreate]: massimo 20 personaggi (character_limits.dart). Solo Dart puro.
import 'character.dart';
import 'character_limits.dart';

class CharacterListing {
  CharacterListing(Iterable<Character> characters, {this.newer = const {}})
      : characters = List.unmodifiable(
            [...characters]..sort((a, b) => sortKey(a.base.name).compareTo(sortKey(b.base.name))));

  static final CharacterListing empty = CharacterListing(const []);

  final List<Character> characters;
  final Set<String> newer;

  Character? byId(String id) => characters.where((c) => c.id == id).firstOrNull;

  /// Si può modificare (false se salvato da una versione più nuova dell'app).
  bool canEdit(String id) => !newer.contains(id);

  /// C'è ancora posto per un personaggio nuovo.
  bool get canCreate => characters.length < maxCharacters;
}

/// Chiave di ordinamento: minuscole, senza accenti italiani comuni.
String sortKey(String name) {
  const from = 'àáâäèéêëìíîïòóôöùúûü';
  const to = 'aaaaeeeeiiiioooouuuu';
  final lower = name.trim().toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}
