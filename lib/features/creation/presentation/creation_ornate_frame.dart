// CREAZIONE — la cornice ornata dei disegni (oro, rombi ai quattro lati, riccioli agli angoli) con
// dentro l'icona della classe, UNICA per Aspetto e Personaggi pronti (30/12/2026). Diventerà il
// posto del ritratto. Solo decorazione: il lettore di schermo non la legge.
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';

/// Altezza rispetto alla larghezza (come nei disegni).
const double _ratio = 1.48;

class CreationOrnateFrame extends StatelessWidget {
  const CreationOrnateFrame({super.key, required this.cls, this.width = 100});

  final CompendiumEntry? cls;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final size = Size(width, width * _ratio);
    return ExcludeSemantics(
      child: CustomPaint(
        size: size,
        painter: _FramePainter(line: p.gold, fill: p.background),
        child: SizedBox.fromSize(size: size, child: Center(child: cls == null ? null : EntryIcon(entry: cls!, size: width * .56))),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({required this.line, required this.fill});

  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(box.deflate(4), const Radius.circular(AtlasRadius.lg));
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas
      ..drawRRect(outer, Paint()..color = fill)
      ..drawRRect(outer, stroke)
      ..drawRRect(outer.deflate(5), stroke..strokeWidth = .75);
    stroke.strokeWidth = 1.5;
    // Riccioli: un piccolo arco fuori da ogni angolo.
    for (final (corner, start) in [(box.topLeft, pi / 2), (box.topRight, pi), (box.bottomRight, -pi / 2), (box.bottomLeft, 0.0)]) {
      final toward = Offset((box.center.dx - corner.dx).sign, (box.center.dy - corner.dy).sign);
      canvas.drawArc(Rect.fromCircle(center: corner + toward * 11, radius: 9), start, pi * 1.5, false, stroke);
    }
    // Rombi a metà dei lati.
    final solid = Paint()..color = line;
    for (final c in [box.topCenter, box.bottomCenter, box.centerLeft, box.centerRight]) {
      final o = Offset.lerp(c, box.center, 4 / (c - box.center).distance)!;
      canvas.drawPath(Path()..addPolygon([o + const Offset(0, -7), o + const Offset(5, 0), o + const Offset(0, 7), o + const Offset(-5, 0)], true), solid);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.line != line || old.fill != fill;
}
