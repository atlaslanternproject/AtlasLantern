// Simbolo di una classe (Q11-4, 09/12/2026): UNICO posto che sceglie il disegno dal
// codice dello stile (core/theme/atlas_style.dart). Pietra, Pergamena e Nessuno non hanno
// un simbolo (null). Lo usano la mappa della Home e, in Q11-5, il simbolo grande degli stili.
// Per aggiungere o cambiare un simbolo: class_symbols_a.dart / class_symbols_b.dart.
import 'dart:ui';
import '../../theme/atlas_style.dart';
import 'class_symbols_a.dart';
import 'class_symbols_b.dart';

/// Disegno di un simbolo: canvas già spostato al centro, lato 2 × r, t in ms, colore c.
typedef ClassSymbolPainter =
    void Function(Canvas canvas, double r, double t, Color c);

const Map<String, ClassSymbolPainter> _symbols = {
  styleBarbarian: barbarianSymbol,
  styleBard: bardSymbol,
  styleCleric: clericSymbol,
  styleDruid: druidSymbol,
  styleFighter: fighterSymbol,
  styleRogue: rogueSymbol,
  styleWizard: wizardSymbol,
  styleMonk: monkSymbol,
  stylePaladin: paladinSymbol,
  styleRanger: rangerSymbol,
  styleSorcerer: sorcererSymbol,
  styleWarlock: warlockSymbol,
};

/// Il simbolo dello stile [style], o null se lo stile non è una classe.
ClassSymbolPainter? classSymbolOf(String style) => _symbols[style];

/// Disegna il simbolo di [style] centrato in [center] (niente se non è una classe).
void paintClassSymbol(
  Canvas canvas,
  String style,
  Offset center,
  double r,
  double t,
  Color c,
) {
  final draw = _symbols[style];
  if (draw == null) return;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  draw(canvas, r, t, c);
  canvas.restore();
}
