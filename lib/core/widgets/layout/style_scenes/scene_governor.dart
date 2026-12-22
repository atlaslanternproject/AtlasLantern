// Fluidità delle scene (regola di CLAUDE.md, 08/12/2026): se il dispositivo fatica,
// la scena si SEMPLIFICA DA SOLA disegnando meno fotogrammi (mai scatti
// dell'interfaccia). Guarda i tempi reali dei fotogrammi dell'app
// (SchedulerBinding.addTimingsCallback: costruzione + disegno sulla GPU):
// - media sopra _slowMs → la scena si ridisegna la metà delle volte (fino a 1/4);
// - media sotto _fastMs → torna pian piano a 30 volte al secondo.
// Un solo "regolatore" per tutta l'app. Se le scene scattano ancora: abbassare _slowMs.
import 'package:flutter/scheduler.dart';

/// Intervallo base tra due disegni della scena (30 al secondo).
const int sceneBaseGapMs = 33;

/// Oltre questo tempo medio per fotogramma (ms) la scena rallenta (60 fps = 16,7).
const double _slowMs = 14;

/// Sotto questo tempo medio la scena torna più fluida.
const double _fastMs = 8;

class SceneGovernor {
  SceneGovernor._();
  static final SceneGovernor instance = SceneGovernor._();

  /// Intervallo attuale tra due disegni della scena (ms): 33, 66 o 132.
  int gapMs = sceneBaseGapMs;
  bool _listening = false;

  void ensureListening() {
    if (_listening) return;
    _listening = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    if (timings.isEmpty) return;
    final avg = timings
            .map((t) => t.buildDuration.inMicroseconds + t.rasterDuration.inMicroseconds)
            .reduce((a, b) => a + b) /
        timings.length /
        1000;
    adjust(avg);
  }

  /// Regola l'intervallo dal tempo medio per fotogramma [avgMs] (anche per i test).
  void adjust(double avgMs) {
    if (avgMs > _slowMs && gapMs < sceneBaseGapMs * 4) gapMs *= 2;
    if (avgMs < _fastMs && gapMs > sceneBaseGapMs) gapMs ~/= 2;
  }
}
