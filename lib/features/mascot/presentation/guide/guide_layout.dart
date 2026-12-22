// Guide di Lucien — DOVE VA IL FUMETTO (prove del 09/12/2026): nella striscia orizzontale
// libera più alta tra gli elementi illuminati (sopra, in mezzo o sotto), così il fumetto
// non copre mai ciò di cui Lucien sta parlando. Solo calcoli, niente widget.
// Se la striscia libera è più bassa di [minBubbleZone] (elemento grande quasi quanto lo
// schermo) non c'è posto: null, e il fumetto va dalla parte opposta all'elemento.
// Se il fumetto finisce troppo in alto o in basso: _gap.
import 'dart:math' as math;
import 'dart:ui';

/// Spazio tra il fumetto e un elemento illuminato.
const double _gap = 8;

/// Altezza minima utile per il fumetto (testo + pulsanti senza scorrere troppo).
const double minBubbleZone = 320;

/// Striscia (dall'alto al basso) per il fumetto in un'area alta [height] con gli elementi
/// illuminati [holes]. Senza elementi: tutta l'area. Con [column] contano solo gli elementi
/// che toccano quella colonna (quella del fumetto: la barra laterale non lo intralcia).
({double top, double bottom, double height})? bubbleZone(
  List<Rect> holes,
  double height, {
  Rect? column,
}) {
  if (column != null) {
    holes = [
      for (final h in holes)
        if (h.left < column.right && h.right > column.left) h,
    ];
  }
  if (holes.isEmpty) return (top: 0, bottom: height, height: height);
  final sorted = [...holes]..sort((a, b) => a.top.compareTo(b.top));
  var best = (top: 0.0, bottom: 0.0);
  var edge = 0.0; // fondo degli elementi già visti
  for (final r in [...sorted, Rect.fromLTRB(0, height, 0, height)]) {
    final top = edge == 0 ? 0.0 : edge + _gap;
    final bottom = r.top >= height ? height : r.top - _gap;
    if (bottom - top > best.bottom - best.top) {
      best = (top: top, bottom: bottom);
    }
    edge = math.max(edge, r.bottom);
  }
  final h = math.max(0.0, best.bottom - best.top);
  if (h < minBubbleZone) return null;
  return (top: best.top, bottom: best.bottom, height: h);
}

/// Colonna centrale di Lucien e del fumetto in un'area larga [width] (come lucien_scene.dart).
Rect bubbleColumn(double width, double height, double frameWidth) {
  final w = math.min(width, frameWidth);
  return Rect.fromLTWH((width - w) / 2, 0, w, height);
}

/// Dove sta Lucien (in basso a sinistra della colonna, misura [size], margine [margin]).
Rect lucienRect(Rect column, double size, double margin) => Rect.fromLTWH(
  column.left + margin,
  column.bottom - margin - size,
  size,
  size,
);
