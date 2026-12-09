// Domande frequenti presentate da Lucien (09/12/2026): divide una risposta lunga in
// "battute" (pezzi da leggere uno alla volta nel fumetto), solo tra una frase e l'altra:
// il testo resta quello scritto a mano nei file di traduzione, niente tagli né aggiunte.
// Se le battute sono troppo lunghe o corte: battutaMaxChars.

/// Lunghezza massima di una battuta (caratteri); una frase sola più lunga resta intera.
const int battutaMaxChars = 220;

/// Divide [text] in battute di al massimo [max] caratteri, tra una frase e l'altra.
List<String> splitBattute(String text, {int max = battutaMaxChars}) {
  final sentences = RegExp(r'[^.!?]+(?:[.!?]+["»)]?|$)\s*')
      .allMatches(text.trim())
      .map((m) => m.group(0)!.trim())
      .where((s) => s.isNotEmpty);
  final out = <String>[];
  var current = '';
  for (final s in sentences) {
    if (current.isEmpty) {
      current = s;
    } else if (current.length + 1 + s.length <= max) {
      current = '$current $s';
    } else {
      out.add(current);
      current = s;
    }
  }
  if (current.isNotEmpty) out.add(current);
  return out.isEmpty ? [text] : out;
}
