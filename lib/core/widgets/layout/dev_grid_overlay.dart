// Griglia di controllo della modalità sviluppatore (03/12/2026): linee sottili
// ogni 8 px (passo degli spazi del tema) e più marcate ogni 48 px (misura minima
// delle aree toccabili, AtlasLayout.minTouchTarget). Non intercetta i tocchi.
// Colore dal tema (error, molto trasparente). Se disturba: cambiare _alpha.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';

const double _step = 8;
const double _alpha = 0.12;

class DevGridOverlay extends StatelessWidget {
  const DevGridOverlay({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _GridPainter(context.atlas.error)),
          ),
        ),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final thin = Paint()..color = color.withValues(alpha: _alpha);
    final strong = Paint()
      ..color = color.withValues(alpha: _alpha * 3)
      ..strokeWidth = 1;
    const major = AtlasLayout.minTouchTarget;
    for (double x = 0; x <= size.width; x += _step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), x % major == 0 ? strong : thin);
    }
    for (double y = 0; y <= size.height; y += _step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), y % major == 0 ? strong : thin);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}
