// PROTOTIPO dadi 3D disegnati nel codice: le forme (d6 cubo, d20 icosaedro) con le
// facce e i numeri. Facce opposte: somma 7 (d6) e 21 (d20), come i dadi veri.
// Altre forme (d4, d8, d10, d12) solo dopo l'ok sul prototipo.
import 'dart:math' as math;
import 'dice_math.dart';

class DiceFace {
  const DiceFace(this.vertices, this.value);
  final List<int>
  vertices; // indici in DiceMesh.points, in senso antiorario da fuori
  final int value;
}

class DiceMesh {
  DiceMesh._(this.points, this.faces);
  final List<Vec3> points; // raggio circa 1
  final List<DiceFace> faces;

  Vec3 center(DiceFace f) {
    var c = const Vec3(0, 0, 0);
    for (final i in f.vertices) {
      c = c + points[i];
    }
    return c * (1 / f.vertices.length);
  }

  /// Normale esterna della faccia (direzione in cui "guarda").
  Vec3 normal(DiceFace f) {
    final a = points[f.vertices[0]],
        b = points[f.vertices[1]],
        c = points[f.vertices[2]];
    return (b - a).cross(c - a).normalized;
  }

  DiceFace faceWith(int value) => faces.firstWhere((f) => f.value == value);

  static final DiceMesh d6 = _cube();
  static final DiceMesh d20 = _icosahedron();

  static DiceMesh _cube() {
    const s = 0.62; // mezzo lato (raggio del cubo ≈ 1)
    final p = [
      for (final x in [-s, s])
        for (final y in [-s, s])
          for (final z in [-s, s]) Vec3(x, y, z),
    ];
    // indice = x*4 + y*2 + z (0 = meno, 1 = più)
    return DiceMesh._(p, const [
      DiceFace([4, 6, 7, 5], 1), // +x
      DiceFace([0, 1, 3, 2], 6), // -x
      DiceFace([2, 3, 7, 6], 2), // +y
      DiceFace([0, 4, 5, 1], 5), // -y
      DiceFace([1, 5, 7, 3], 3), // +z
      DiceFace([0, 2, 6, 4], 4), // -z
    ]);
  }

  static DiceMesh _icosahedron() {
    final g = (1 + math.sqrt(5)) / 2, k = 1 / math.sqrt(1 + g * g);
    final p = <Vec3>[
      for (final a in [-1.0, 1.0])
        for (final b in [-g, g]) ...[
          Vec3(0, a, b),
          Vec3(a, b, 0),
          Vec3(b, 0, a),
        ],
    ].map((v) => v * k).toList();
    // Facce: terne di vertici tutti a distanza "lato" fra loro.
    final edge = 2 * k;
    bool near(int i, int j) => ((p[i] - p[j]).length - edge).abs() < 1e-6;
    final tri = <List<int>>[];
    for (var i = 0; i < p.length; i++) {
      for (var j = i + 1; j < p.length; j++) {
        for (var l = j + 1; l < p.length; l++) {
          if (near(i, j) && near(j, l) && near(i, l)) {
            final n = (p[j] - p[i]).cross(p[l] - p[i]);
            final c = p[i] + p[j] + p[l];
            tri.add(
              n.dot(c) > 0 ? [i, j, l] : [i, l, j],
            ); // senso antiorario da fuori
          }
        }
      }
    }
    // Numeri: ogni faccia e la sua opposta sommano 21.
    final values = List<int>.filled(tri.length, 0);
    Vec3 c(List<int> t) => (p[t[0]] + p[t[1]] + p[t[2]]).normalized;
    var next = 1;
    for (var i = 0; i < tri.length; i++) {
      if (values[i] != 0) continue;
      final opposite = List.generate(
        tri.length,
        (j) => j,
      ).firstWhere((j) => c(tri[j]).dot(c(tri[i])) < -0.999);
      values[i] = next;
      values[opposite] = 21 - next;
      next++;
    }
    return DiceMesh._(p, [
      for (var i = 0; i < tri.length; i++) DiceFace(tri[i], values[i]),
    ]);
  }
}
