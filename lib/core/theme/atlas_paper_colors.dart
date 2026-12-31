// Colori della SCHEDA DI CARTA (disegno "pdf-pagina1", 31/12/2026): sono fissi, non seguono il tema,
// perché la pagina si stampa su carta chiara. Due versioni: a colori e in bianco e nero.
// Se in stampa si legge poco: scurire qui.
import 'package:flutter/painting.dart';

class AtlasPaperColors {
  const AtlasPaperColors._({required this.sheet, required this.box, required this.ink, required this.muted, required this.main, required this.accent, required this.line, required this.band});

  /// Foglio e fondo dei riquadri.
  final Color sheet;
  final Color box;

  /// Testi, testi piccoli.
  final Color ink;
  final Color muted;

  /// Bordi e titoli: principali (blu) e di carattere, storia e magia (oro).
  final Color main;
  final Color accent;

  /// Righe per scrivere a mano e righe alternate delle tabelle.
  final Color line;
  final Color band;

  static const color = AtlasPaperColors._(
    sheet: Color(0xFFF6F0E4),
    box: Color(0xFFFFFDF7),
    ink: Color(0xFF111827),
    muted: Color(0xFF4B5563),
    main: Color(0xFF1F4E82),
    accent: Color(0xFF86660F),
    line: Color(0xFFCFC6A8),
    band: Color(0xFFF6F0E4),
  );

  static const mono = AtlasPaperColors._(
    sheet: Color(0xFFFFFFFF),
    box: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    muted: Color(0xFF444444),
    main: Color(0xFF000000),
    accent: Color(0xFF000000),
    line: Color(0xFFBBBBBB),
    band: Color(0xFFF0F0F0),
  );
}
