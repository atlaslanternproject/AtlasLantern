// SPERIMENTALE (Q11-2): palpebre che sbattono e bocca che "parla" disegnate sopra
// l'immagine di Lucien. Si vede solo con l'interruttore della modalità sviluppatore
// (Impostazioni > Sviluppatore > "Lucien: palpebre e bocca"). Se non convince resta
// spento: le immagini da sole bastano.
// Funziona solo sulle espressioni con le misure qui sotto (in proporzione 0..1
// dell'immagine 512 px). Se le palpebre non coprono bene gli occhi: correggere _faces.
import 'dart:ui' show lerpDouble;
import 'package:flutter/widgets.dart';
import '../../theme/atlas_mascot_colors.dart';
import 'lucien_mood.dart';

/// Occhio sinistro, occhio destro (centro, larghezza, altezza) e bocca (centro).
typedef _Face = ({Rect left, Rect right, Offset mouth});

const Map<LucienMood, _Face> _faces = {
  LucienMood.neutro: (
    left: Rect.fromLTWH(0.385, 0.600, 0.080, 0.058),
    right: Rect.fromLTWH(0.570, 0.567, 0.080, 0.058),
    mouth: Offset(0.505, 0.723),
  ),
};

/// true = l'espressione ha le misure per palpebre e bocca.
bool hasLiveFace(LucienMood mood) => _faces.containsKey(mood);

class MascotLiveFacePainter extends CustomPainter {
  MascotLiveFacePainter({required this.mood, required this.blink, required this.talk});

  final LucienMood mood;

  /// 0 = occhi aperti, 1 = chiusi.
  final double blink;

  /// 0 = bocca chiusa, 1 = aperta.
  final double talk;

  @override
  void paint(Canvas canvas, Size size) {
    final f = _faces[mood];
    if (f == null) return;
    Rect px(Rect r) =>
        Rect.fromLTWH(r.left * size.width, r.top * size.height, r.width * size.width, r.height * size.height);
    if (blink > 0) {
      for (final eye in [px(f.left), px(f.right)]) {
        final lid = Rect.fromLTWH(eye.left, eye.top, eye.width, eye.height * blink);
        canvas.drawRRect(
          RRect.fromRectAndRadius(lid, Radius.circular(eye.height / 3)),
          Paint()..color = mascotSkin,
        );
        final y = lid.bottom;
        canvas.drawLine(
          Offset(eye.left, y),
          Offset(eye.right, y),
          Paint()
            ..color = mascotLash
            ..strokeWidth = size.width * 0.006
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    if (talk > 0) {
      final m = Offset(f.mouth.dx * size.width, f.mouth.dy * size.height);
      canvas.drawOval(
        Rect.fromCenter(
          center: m,
          width: size.width * 0.03,
          height: lerpDouble(1, size.width * 0.025, talk)!,
        ),
        Paint()..color = mascotLash,
      );
    }
  }

  @override
  bool shouldRepaint(MascotLiveFacePainter old) => old.blink != blink || old.talk != talk || old.mood != mood;
}
