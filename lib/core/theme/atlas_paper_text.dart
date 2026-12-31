// Stili dei testi della SCHEDA DI CARTA (31/12/2026): misure del foglio A4 (12 = 9 punti in stampa),
// non dello schermo, quindi non seguono la grandezza del testo scelta nell'app. Colori: AtlasPaperColors.
// Se in stampa un testo è troppo piccolo: cambiare qui.
import 'package:flutter/widgets.dart';
import 'atlas_typography.dart';

abstract final class AtlasPaperText {
  /// Testo dei riquadri; quando non ci sta si rimpicciolisce fino a [minSize].
  static const double minSize = 7.5;
  static const body = TextStyle(fontSize: 12, height: 1.25, fontWeight: FontWeight.normal, decoration: TextDecoration.none);
  static TextStyle sized(TextStyle base, double size) => base.copyWith(fontSize: size);

  /// Note, intestazioni delle tabelle e piede.
  static const small = TextStyle(fontSize: 10);
  static const smallStrong = TextStyle(fontSize: 10, height: 1.1, fontWeight: FontWeight.bold);

  /// Sotto un valore: "Classe e livello", "Punteggio".
  static const tiny = TextStyle(fontSize: 9.5);

  /// Righe di abilità e tabelle.
  static const row = TextStyle(fontSize: 11, height: 1.1);
  static const rowStrong = TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.bold);

  /// Dati della testata, punteggi, Dadi Vita.
  static const field = TextStyle(fontSize: 14, height: 1.1, fontWeight: FontWeight.bold);

  /// Titolo del riquadro, con il carattere dei titoli.
  static TextStyle label(BuildContext context) => const TextStyle(fontSize: 9, height: 1.2, letterSpacing: .5, fontWeight: FontWeight.bold).withTitleFont(context);

  /// Numeri grandi: CA e Iniziativa; modificatori e CD.
  static TextStyle number(BuildContext context) => AtlasText.sectionTitle.copyWith(fontSize: 22, height: 1.2).withTitleFont(context);
  static TextStyle modifier(BuildContext context) => AtlasText.sectionTitle.copyWith(fontSize: 20, height: 1.1).withTitleFont(context);

  /// Nome del personaggio: più è lungo, più è piccolo (massimo 40 caratteri).
  static TextStyle name(BuildContext context, int length) =>
      AtlasText.sectionTitle.copyWith(fontSize: length > 26 ? 13 : length > 16 ? 16 : 22, height: 1.15).withTitleFont(context);
}
