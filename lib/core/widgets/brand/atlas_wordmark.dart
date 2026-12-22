// Scritta "ATLAS" del logo con la A senza barra (Λ), decisione del 04/12/2026.
// Disegnata con le forme di atlas_wordmark_path.dart (Cinzel), quindi resta uguale
// anche con il carattere Lexend attivo: è un marchio, non un testo.
// Usata solo da AtlasBrand (avvio, intestazione, Home, Informazioni).
// I testi normali in Cinzel NON cambiano: lì la A ha la sua barra.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import 'atlas_wordmark_path.dart';

/// Parte dell'altezza del riquadro occupata dalle lettere
/// (se la scritta sembra troppo grande o piccola, cambiare questo numero).
const double _lettersShare = 0.62;

class AtlasWordmark extends StatelessWidget {
  const AtlasWordmark({super.key, required this.height});

  /// Altezza del riquadro della scritta (come il vecchio nameSize).
  final double height;

  @override
  Widget build(BuildContext context) {
    final scale = height * _lettersShare / atlasWordmarkHeight;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(atlasWordmarkWidth * scale, height),
        painter: _WordmarkPainter(context.atlas.textPrimary),
      ),
    );
  }
}

class _WordmarkPainter extends CustomPainter {
  _WordmarkPainter(this.color);

  final Color color;
  static final Path _path = buildAtlasWordmarkPath();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / atlasWordmarkWidth;
    final drawn = atlasWordmarkHeight * scale;
    canvas
      ..save()
      // Centra le lettere in verticale nel riquadro.
      ..translate(0, (size.height - drawn) / 2 - atlasWordmarkTop * scale)
      ..scale(scale);
    canvas.drawPath(_path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WordmarkPainter old) => old.color != color;
}
