// Stili dei testi di AtlasLantern: UNICA fonte di misure e pesi dei testi
// (approvati nella tabella di coerenza del 02/12/2026, stessi valori di prima).
// Il colore NON è qui: si aggiunge con .copyWith(color: context.atlas.<ruolo>).
// Il carattere (Alegreya, o Lexend per la dislessia) arriva dal tema, quindi vale
// per tutti gli stili. Se un testo è troppo grande o piccolo: cambiarlo qui.
// Titoli (pageTitle, cardTitle): carattere Cinzel (approvato il 02/12/2026), da
// applicare con .withTitleFont(context). Con Lexend attivo vince Lexend: la
// leggibilità viene prima dello stile.
import 'package:flutter/material.dart';

/// Carattere per la dislessia (Impostazioni > Aspetto), dichiarato nel pubspec.
const atlasDyslexiaFont = 'Lexend';

/// Carattere dei titoli, dichiarato nel pubspec.
const atlasTitleFont = 'Cinzel';

/// Carattere di tutti gli altri testi (decisione del 03/12/2026), dichiarato nel pubspec.
const atlasBodyFont = 'Alegreya';

class AtlasText {
  AtlasText._();

  /// Titolo di pagina (intestazione fissa: impostazioni, dadi).
  static const pageTitle = TextStyle(fontSize: 28, fontWeight: FontWeight.bold);

  /// Titolo di pagina in un'intestazione bassa sul telefono (creazione, 30/12/2026).
  static const compactTitle = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

  /// Titolo di un riquadro (accesso, registrazione, verifica email, nome del dado).
  static const cardTitle = TextStyle(fontSize: 26, fontWeight: FontWeight.bold);

  /// Titolo di una sezione dentro una pagina (es. "Modalità lancio dei dadi").
  static const sectionTitle = TextStyle(fontSize: 20, fontWeight: FontWeight.bold);

  /// Titolo di una scelta a card (es. "Manuale", "Automatico").
  static const optionTitle = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);

  /// Numero grande del risultato di un tiro.
  static const rollResult = TextStyle(fontSize: 42, fontWeight: FontWeight.bold);

  /// Scritta "ATLAS" del marchio (Cinzel con .withTitleFont, lettere spaziate).
  static const brandName = TextStyle(fontSize: 28, letterSpacing: 5);

  /// Testo dei pulsanti principali.
  static const button = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

  /// Testo in evidenza, non in grassetto (es. "Accesso con Google...").
  static const lead = TextStyle(fontSize: 18);

  /// Testo normale dei riquadri.
  static const body = TextStyle(fontSize: 16, height: 1.5);

  /// Nome in una casella stretta (creazione, 30/12/2026): il testo normale, rimpicciolito a [size]
  /// perché la parola più lunga non si spezzi; mai sotto [tileNameMin].
  static const double tileNameMin = 12;
  static TextStyle tileName(double size) => body.copyWith(fontSize: size < tileNameMin ? tileNameMin : size, height: 1.2);

  /// Sottotitolo dell'intestazione.
  static const subtitle = TextStyle(fontSize: 14);

  /// Didascalia (voci della barra di navigazione).
  static const caption = TextStyle(fontSize: 11);
}

extension AtlasTitleFontStyle on TextStyle {
  /// Stesso stile con il carattere dei titoli: Cinzel, oppure Lexend se è attivo.
  TextStyle withTitleFont(BuildContext context) {
    final appFont = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    return copyWith(fontFamily: appFont == atlasDyslexiaFont ? atlasDyslexiaFont : atlasTitleFont);
  }
}
