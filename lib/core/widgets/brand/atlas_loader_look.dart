// Come appare AtlasLoader in ogni istante (anteprima approvata il 03/12/2026).
// Solo calcoli (niente widget): coperto da test/atlas_loader_test.dart.
// - Normale (versione B): le punte N → E → S → O si accendono una dopo l'altra e
//   la fiamma cresce a ogni punta.
//   · avanzamento noto: ogni quarto accende una punta; la quarta punta e la fiamma
//     piena arrivano SOLO a caricamento finito;
//   · avanzamento non noto: le punte girano finché non finisce, poi si accendono
//     tutte insieme.
// - "Riduci animazioni" (versione A): si accende solo la lanterna, man mano, senza
//   tremolio né punte che girano; a fine caricamento si accende la bussola.
// Se l'animazione è troppo veloce/lenta: cambiare le costanti qui sotto.
import 'dart:math' as math;
import 'atlas_emblem_painter.dart';

/// Tempo per cui resta accesa ogni punta quando l'avanzamento non è noto.
const double loaderStepSeconds = 0.35;

/// Tremolio della fiamma (solo animazioni normali).
double _flicker(double t) => 1 + 0.05 * math.sin(t * 1000 / 90);

AtlasEmblemLook loaderLook({
  required double? progress,
  required double seconds,
  required bool reduceMotion,
  required bool finished,
}) {
  const off = [false, false, false, false];
  if (finished || (progress != null && progress >= 1)) {
    return const AtlasEmblemLook(
      pointsLit: [true, true, true, true],
      flame: 1,
      glow: 1,
      pointOffOpacity: .25,
    );
  }
  if (reduceMotion) {
    // Versione A: solo la fiamma cresce (con avanzamento noto segue il caricamento,
    // altrimenti si avvicina piano al 90%).
    final p = progress ?? 0.9 * (1 - math.exp(-seconds / 3));
    return AtlasEmblemLook(
      pointsLit: off,
      flame: math.max(.15, p),
      glow: p * .55,
      ringOpacity: .35,
      pointOffOpacity: .25,
    );
  }
  if (progress != null) {
    // Versione B, avanzamento noto: la quarta punta solo a caricamento finito.
    final n = math.min(3, (progress.clamp(0, 1) * 4 + 0.0001).floor());
    return AtlasEmblemLook(
      pointsLit: [for (var i = 0; i < 4; i++) i < n],
      flame: math.max(.12, n / 4 * _flicker(seconds)),
      glow: n / 4,
      ringOpacity: .35,
      pointOffOpacity: .25,
    );
  }
  // Versione B, avanzamento non noto: una punta alla volta, in giro.
  final current = (seconds / loaderStepSeconds).floor() % 4;
  return AtlasEmblemLook(
    pointsLit: [for (var i = 0; i < 4; i++) i == current],
    flame: .5 * _flicker(seconds),
    glow: .3,
    ringOpacity: .35,
    pointOffOpacity: .25,
  );
}
