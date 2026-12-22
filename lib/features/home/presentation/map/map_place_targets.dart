// Mappa della Home — RIQUADRI DEI LUOGHI PER LA GUIDA (correzioni del 09/12/2026).
// I luoghi sono disegnati (home_map_painter.dart), non sono widget: qui si mette sopra
// ogni luogo un riquadro invisibile (disegno + etichetta) con il suo GuideTarget, così la
// guida di Lucien può illuminare proprio il luogo di cui parla (es. Taverna e Tavolo).
// Non intercetta i tocchi. Se il riquadro è troppo piccolo o grande: _halfWidth, _below.
import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../mascot/presentation/guide/guide_steps.dart';
import '../../../mascot/presentation/guide/guide_target.dart';
import '../../domain/home_place.dart';
import 'home_map_layout.dart';

/// Metà larghezza del riquadro (unità della tavola) e minimo in px (etichetta).
const double _halfWidth = 56;
const double _minHalf = 64;

/// Spazio sotto il punto alto dell'etichetta: un'etichetta alta 48 px + margine.
const double _below = AtlasLayout.minTouchTarget + 8;

class MapPlaceTargets extends StatelessWidget {
  const MapPlaceTargets({super.key, required this.fit});
  final HomeMapFit fit;

  @override
  Widget build(BuildContext context) {
    final text = MediaQuery.textScalerOf(context).scale(1);
    return IgnorePointer(
      child: Stack(
        children: [
          for (final p in HomePlace.values) _box(p, text),
        ],
      ),
    );
  }

  Widget _box(HomePlace p, double text) {
    final c = fit.placeAt(p);
    final half = math.max(_halfWidth * fit.scale, _minHalf * text);
    final top = c.dy - _halfWidth * fit.scale;
    final bottom = fit.labelAt(p).dy + _below * text;
    return Positioned(
      left: c.dx - half,
      top: top,
      width: half * 2,
      height: bottom - top,
      child: GuideTarget(id: GuideTargets.place(p.name), child: const SizedBox.expand()),
    );
  }
}
