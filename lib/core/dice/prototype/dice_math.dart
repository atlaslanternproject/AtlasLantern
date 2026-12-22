// PROTOTIPO dadi 3D disegnati nel codice (modalità sviluppatore, 07/12/2026).
// Matematica minima per ruotare i dadi: vettori 3D e quaternioni (rotazioni senza
// "blocchi"). Nessuna libreria in più. Se un dado ruota in modo strano: Quat.mul/rotate.
import 'dart:math' as math;

class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x, y, z;

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double k) => Vec3(x * k, y * k, z * k);
  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) =>
      Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  Vec3 get normalized {
    final l = length;
    return l == 0 ? this : this * (1 / l);
  }
}

/// Rotazione come quaternione (w, x, y, z), sempre normalizzato.
class Quat {
  const Quat(this.w, this.x, this.y, this.z);
  final double w, x, y, z;

  static const identity = Quat(1, 0, 0, 0);

  factory Quat.axisAngle(Vec3 axis, double angle) {
    final a = axis.normalized, s = math.sin(angle / 2);
    return Quat(math.cos(angle / 2), a.x * s, a.y * s, a.z * s);
  }

  /// Rotazione più corta che porta la direzione [from] su [to].
  factory Quat.between(Vec3 from, Vec3 to) {
    final f = from.normalized, t = to.normalized;
    final d = f.dot(t);
    if (d > 0.999999) return identity;
    if (d < -0.999999) {
      // Opposti: mezzo giro attorno a un asse qualsiasi perpendicolare.
      var axis = const Vec3(1, 0, 0).cross(f);
      if (axis.length < 1e-6) axis = const Vec3(0, 1, 0).cross(f);
      return Quat.axisAngle(axis, math.pi);
    }
    final c = f.cross(t);
    return Quat(1 + d, c.x, c.y, c.z).normalized;
  }

  Quat operator *(Quat o) => Quat(
    w * o.w - x * o.x - y * o.y - z * o.z,
    w * o.x + x * o.w + y * o.z - z * o.y,
    w * o.y - x * o.z + y * o.w + z * o.x,
    w * o.z + x * o.y - y * o.x + z * o.w,
  );

  Quat get normalized {
    final l = math.sqrt(w * w + x * x + y * y + z * z);
    return Quat(w / l, x / l, y / l, z / l);
  }

  Vec3 rotate(Vec3 v) {
    final r = this * Quat(0, v.x, v.y, v.z) * Quat(w, -x, -y, -z);
    return Vec3(r.x, r.y, r.z);
  }

  /// Passaggio morbido da [a] a [b] (t da 0 a 1).
  static Quat slerp(Quat a, Quat b, double t) {
    var d = a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z;
    var e = b;
    if (d < 0) {
      d = -d;
      e = Quat(-b.w, -b.x, -b.y, -b.z);
    }
    if (d > 0.9995) {
      return Quat(
        a.w + (e.w - a.w) * t,
        a.x + (e.x - a.x) * t,
        a.y + (e.y - a.y) * t,
        a.z + (e.z - a.z) * t,
      ).normalized;
    }
    final th = math.acos(d), s = math.sin(th);
    final ka = math.sin((1 - t) * th) / s, kb = math.sin(t * th) / s;
    return Quat(
      a.w * ka + e.w * kb,
      a.x * ka + e.x * kb,
      a.y * ka + e.y * kb,
      a.z * ka + e.z * kb,
    );
  }
}
