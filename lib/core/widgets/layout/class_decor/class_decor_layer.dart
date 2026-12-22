// Q11-5 (09/12/2026) — Strato FERMO degli stili delle classi: texture propria
// (class_textures.dart) + bordi decorati ai lati (class_borders.dart).
// Disegnato una volta sola (RepaintBoundary, nessun ticker): non pesa sui fotogrammi.
// Bardo, Pietra, Pergamena e Nessuno: niente (restano come approvati).
import 'package:flutter/material.dart';
import '../../../theme/atlas_palette.dart';
import '../../../theme/atlas_style.dart';
import 'class_borders.dart';
import 'class_textures.dart';

/// true se lo stile ha texture e bordi propri (classi tranne il Bardo).
bool hasClassDecor(String style) => atlasStyleOf(style).isClass && style != styleBard;

class ClassDecorLayer extends StatelessWidget {
  const ClassDecorLayer({super.key, required this.style});
  final String style;

  @override
  Widget build(BuildContext context) {
    if (!hasClassDecor(style)) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ClassDecorPainter(style, context.atlas.textureInk),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ClassDecorPainter extends CustomPainter {
  _ClassDecorPainter(this.style, this.ink);
  final String style;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    paintClassTexture(canvas, size, style, ink);
    paintClassBorders(canvas, size, style, ink);
  }

  @override
  bool shouldRepaint(_ClassDecorPainter old) => old.style != style || old.ink != ink;
}
