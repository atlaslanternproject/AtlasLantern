// PROTOTIPO dadi 3D: movimento del dado sullo schermo. NON decide il risultato: lo
// riceve già tirato (DiceService, le regole) e alla fine porta quella faccia verso
// chi guarda. Fisica semplice: lancio da un lato, rimbalzi sui bordi, attrito, poi
// "posa" morbida sulla faccia giusta, AL CENTRO dell'area (08/12/2026: prima si fermava
// dove capitava, anche sopra i pulsanti).
// Valori da regolare se il lancio sembra troppo lento/veloce: _Tuning qui sotto.
import 'dart:math' as math;
import 'dart:ui' show Offset, Size;
import 'dice_math.dart';
import 'dice_mesh.dart';

class _Tuning {
  static const restitution = 0.62; // energia che resta dopo un rimbalzo
  static const friction =
      1.6; // rallentamento al secondo (più alto = si ferma prima)
  static const spinPerSpeed = 0.012; // rotazione legata alla velocità (rotola)
  static const rollTime = 1.5; // secondi di rotolamento libero
  static const settleTime = 0.55; // secondi per posarsi sulla faccia giusta
  static const cubeTiltUp =
      -0.42; // d6 fermo: quanto si vede la faccia di sopra
  static const cubeTiltSide =
      -0.5; // d6 fermo: faccia di lato (negativo = il risultato guarda la luce)
}

class DicePhysics {
  DicePhysics({
    required this.mesh,
    required this.result,
    required this.area,
    required this.radius,
    math.Random? random,
  }) {
    final r = random ?? math.Random();
    // Parte da un bordo a caso (sinistra o destra), lanciato verso il centro.
    final fromLeft = r.nextBool();
    position = Offset(
      fromLeft ? radius : area.width - radius,
      area.height * (0.25 + r.nextDouble() * 0.5),
    );
    final speed = 900 + r.nextDouble() * 500;
    final angle = (r.nextDouble() - 0.5) * 0.9;
    velocity =
        Offset(math.cos(angle), math.sin(angle)) * speed * (fromLeft ? 1 : -1);
    orientation = Quat.axisAngle(
      Vec3(r.nextDouble(), r.nextDouble(), r.nextDouble() + .1),
      r.nextDouble() * 6,
    );
    // Orientamento finale: la faccia del risultato verso chi guarda (+z).
    final face = mesh.faceWith(result);
    final toViewer = Quat.between(mesh.normal(face), const Vec3(0, 0, 1));
    if (mesh.faces.length <= 6) {
      // d6 (08/12/2026): girato SOLO attorno alla faccia del risultato (di 90° più un
      // filo), poi inclinato in alto e di lato → si vede un cubo con 3 facce, non un
      // rombo. Più inclinazione = facce laterali più grandi: _Tuning.cubeTilt*.
      // Numero del risultato DRITTO: il lato "orizzontale" della faccia va in
      // orizzontale sullo schermo (+ un filo a caso). Vedi _numberOnFace nel painter.
      final v = face.vertices;
      final u = toViewer.rotate(mesh.points[v[1]] - mesh.points[v[0]]);
      final spin = Quat.axisAngle(
        const Vec3(0, 0, 1),
        -math.atan2(u.y, u.x) + (r.nextDouble() - 0.5) * 0.2,
      );
      target =
          Quat.axisAngle(const Vec3(0, 1, 0), _Tuning.cubeTiltSide) *
          Quat.axisAngle(const Vec3(1, 0, 0), _Tuning.cubeTiltUp) *
          spin *
          toViewer;
    } else {
      // d20 (approvato): leggera inclinazione e rotazione a caso.
      final tilt = Quat.axisAngle(const Vec3(1, -1, 0), 0.12);
      target =
          Quat.axisAngle(const Vec3(0, 0, 1), r.nextDouble() * 2 * math.pi) *
          tilt *
          toViewer;
    }
  }

  final DiceMesh mesh;
  final int result;
  final Size area;
  final double radius;
  late Offset position;
  late Offset velocity;
  late Quat orientation;
  late final Quat target;
  double time = 0;
  Quat? _settleFrom;
  Offset? _settlePos;

  /// Dove si ferma: il centro dell'area.
  Offset get rest => Offset(area.width / 2, area.height / 2);

  static double get duration => _Tuning.rollTime + _Tuning.settleTime;
  bool get done => time >= duration;

  /// Avanza di [dt] secondi.
  void step(double dt) {
    time += dt;
    if (time < _Tuning.rollTime) {
      position += velocity * dt;
      _bounce();
      velocity = velocity * math.exp(-_Tuning.friction * dt);
      // Rotola: asse perpendicolare al movimento, velocità di rotazione ∝ velocità.
      final axis = Vec3(-velocity.dy, velocity.dx, 0);
      final angle = velocity.distance * _Tuning.spinPerSpeed * dt;
      if (axis.length > 0) {
        orientation = (Quat.axisAngle(axis, angle) * orientation).normalized;
      }
    } else {
      _settleFrom ??= orientation;
      _settlePos ??= position;
      final t = ((time - _Tuning.rollTime) / _Tuning.settleTime).clamp(
        0.0,
        1.0,
      );
      final ease = 1 - math.pow(1 - t, 3).toDouble(); // rallenta alla fine
      orientation = Quat.slerp(_settleFrom!, target, ease);
      position = Offset.lerp(_settlePos, rest, ease)!;
    }
  }

  void _bounce() {
    var p = position, v = velocity;
    if (p.dx < radius || p.dx > area.width - radius) {
      v = Offset(-v.dx * _Tuning.restitution, v.dy);
      p = Offset(p.dx.clamp(radius, area.width - radius), p.dy);
    }
    if (p.dy < radius || p.dy > area.height - radius) {
      v = Offset(v.dx, -v.dy * _Tuning.restitution);
      p = Offset(p.dx, p.dy.clamp(radius, area.height - radius));
    }
    position = p;
    velocity = v;
  }

  /// "Riduci animazioni": subito fermo al centro, con il risultato in vista.
  void finishNow() {
    time = duration;
    position = rest;
    velocity = Offset.zero;
    orientation = target;
  }
}
