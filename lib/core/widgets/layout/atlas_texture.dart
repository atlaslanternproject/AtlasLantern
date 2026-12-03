// Texture dello sfondo (Impostazioni > Aspetto, 03/12/2026): pergamena (predefinita),
// pietra oppure nessuna. Disegnata dal codice (niente immagini, niente AI): segni
// pseudo-casuali sempre uguali (seme fisso), colore dal token textureInk, molto
// trasparenti per non disturbare la lettura. Disegnata una volta e messa da parte
// (RepaintBoundary): non pesa mentre si scorre.
// La scelta arriva da AtlasTextureScope (messo in app.dart).
// Se la texture è troppo forte o debole: cambiare le opacità qui sotto.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_texture_kinds.dart';

export '../../theme/atlas_texture_kinds.dart';


/// Texture scelta, per tutta l'app (app.dart). Senza scope: nessuna texture.
class AtlasTextureScope extends InheritedWidget {
  const AtlasTextureScope({super.key, required this.kind, required super.child});
  final String kind;

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AtlasTextureScope>()?.kind ?? textureNone;

  @override
  bool updateShouldNotify(AtlasTextureScope old) => old.kind != kind;
}

/// Strato della texture (vuoto con "nessuna"), disegnato una volta sola.
class AtlasTextureLayer extends StatelessWidget {
  const AtlasTextureLayer({super.key, required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context) {
    if (kind == textureNone) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: AtlasTexturePainter(kind: kind, ink: context.atlas.textureInk),
        ),
      ),
    );
  }
}

class AtlasTexturePainter extends CustomPainter {
  AtlasTexturePainter({required this.kind, required this.ink});
  final String kind;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7); // seme fisso: stessa texture a ogni avvio
    final area = size.width * size.height;
    if (kind == textureParchment) {
      // Macchie morbide + fibre corte.
      for (var i = 0; i < area / 9000; i++) {
        final paint = Paint()
          ..color = ink.withValues(alpha: 0.015 + random.nextDouble() * 0.025)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
        canvas.drawCircle(Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
            20 + random.nextDouble() * 70, paint);
      }
      final fiber = Paint()
        ..color = ink.withValues(alpha: 0.05)
        ..strokeWidth = 0.6;
      for (var i = 0; i < area / 2500; i++) {
        final start = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
        final angle = random.nextDouble() * math.pi;
        final len = 4 + random.nextDouble() * 10;
        canvas.drawLine(start, start + Offset(math.cos(angle) * len, math.sin(angle) * len), fiber);
      }
    } else if (kind == textureStone) {
      // Grana fine + qualche venatura.
      for (var i = 0; i < area / 260; i++) {
        final paint = Paint()..color = ink.withValues(alpha: 0.03 + random.nextDouble() * 0.05);
        canvas.drawCircle(Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
            0.4 + random.nextDouble() * 1.1, paint);
      }
      final vein = Paint()
        ..color = ink.withValues(alpha: 0.06)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < area / 120000 + 2; i++) {
        var p = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
        final path = Path()..moveTo(p.dx, p.dy);
        for (var s = 0; s < 6; s++) {
          p += Offset((random.nextDouble() - 0.5) * 60, random.nextDouble() * 40);
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, vein);
      }
    }
  }

  @override
  bool shouldRepaint(AtlasTexturePainter old) => old.kind != kind || old.ink != ink;
}
