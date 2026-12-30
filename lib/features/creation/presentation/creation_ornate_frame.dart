// CREAZIONE — la cornice ornata dei disegni (oro, rombi ai quattro lati, riccioli agli angoli) con
// dentro il ritratto o l'icona della classe, UNICA per Aspetto, scheda, Casuale e Personaggi pronti
// (30/12/2026). Fondo viola sfumato (atlas_scene_colors.dart); linee e riccioli crescono con la
// larghezza. Solo decorazione: il lettore di schermo non la legge.
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_scene_colors.dart';
import '../../characters/presentation/portrait/ornate_portrait.dart';

class CreationOrnateFrame extends StatelessWidget {
  const CreationOrnateFrame({super.key, required this.cls, this.portrait, this.width = 100});

  final CompendiumEntry? cls;

  /// Al posto dell'icona della classe; null = nessun ritratto.
  final ImageProvider? portrait;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final size = Size(width, width * ornateFrameRatio);
    final icon = cls == null ? const SizedBox() : EntryIcon(entry: cls!, size: width * .56);
    return ExcludeSemantics(
      child: CustomPaint(
        size: size,
        painter: _FramePainter(line: p.gold, light: Theme.of(context).brightness == Brightness.light),
        child: SizedBox.fromSize(size: size, child: portrait == null ? Center(child: icon) : OrnatePortrait(image: portrait!, fallback: icon, scale: width / 100)),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({required this.line, required this.light});

  final Color line;
  final bool light;

  /// Le misure qui sotto sono quelle di una cornice larga 100.
  @override
  void paint(Canvas canvas, Size real) {
    canvas.save();
    canvas.scale(real.width / 100);
    final size = Size(100, real.height * 100 / real.width);
    final box = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(box.deflate(4), const Radius.circular(AtlasRadius.lg));
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas
      ..drawRRect(outer, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0, .55, 1], colors: frameGradient(light: light)).createShader(box))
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
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.line != line || old.light != light;
}
