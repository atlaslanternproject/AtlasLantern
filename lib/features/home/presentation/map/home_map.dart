// Mappa della Home (Q11-4, 09/12/2026, mockup Main): disegno (home_map_painter.dart)
// + etichette toccabili (map_labels.dart). Si entra in un luogo toccando l'etichetta o
// il disegno: il luogo si ingrandisce e la pagina si apre (300 ms); con "Riduci
// animazioni" solo una dissolvenza di 150 ms (durate in _zoom/_fade).
// Animazioni leggere: un solo ticker, al massimo 30 disegni al secondo, meno se il
// dispositivo fatica (scene_governor.dart), ferme quando la pagina non si vede o con
// "Riduci animazioni" (come atlas_style_layer.dart). Il colore segue lo stile.
// Sul computer (correzioni del 09/12/2026, punto 2): mano e alone più forte sul luogo
// sotto il mouse; con Tab si raggiungono le etichette (map_labels.dart).
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/layout/atlas_style_layer.dart'
    show atlasSceneAnimation;
import '../../../../core/widgets/layout/style_scenes/scene_governor.dart';
import '../../../../core/widgets/layout/style_scenes/style_scene.dart'
    show sceneStillTime;
import '../../domain/home_place.dart';
import 'home_map_layout.dart';
import 'home_map_painter.dart';
import 'map_labels.dart';
import 'map_place_targets.dart';
import 'map_places.dart';

const Duration _zoom = Duration(milliseconds: 300);
const Duration _fade = Duration(milliseconds: 150);

/// Distanza (unità della tavola) entro cui un tocco sul disegno vale come il luogo.
const double _hitRadius = 48;

/// Spazio sotto la tavola per le etichette, con il testo al 100 %.
const double _labelRoom = 40;

class HomeMap extends StatefulWidget {
  const HomeMap({
    super.key,
    required this.style,
    required this.onEnter,
    this.badges = const {},
  });
  final String style;
  final ValueChanged<HomePlace> onEnter;
  final Set<HomePlace> badges;

  @override
  State<HomeMap> createState() => _HomeMapState();
}

class _HomeMapState extends State<HomeMap> with TickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: _zoom,
  );
  final _time = ValueNotifier<double>(sceneStillTime);
  Duration _last = Duration.zero;
  HomePlace? _pressed;
  HomePlace? _hovered;
  bool _still = false;

  void _tick(Duration now) {
    if ((now - _last).inMilliseconds < SceneGovernor.instance.gapMs) return;
    _last = now;
    _time.value = sceneStillTime + now.inMicroseconds / 1000;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context) || !atlasSceneAnimation;
    if (_still && _ticker.isActive) {
      _ticker.stop();
      _time.value = sceneStillTime;
    } else if (!_still && !_ticker.isActive) {
      SceneGovernor.instance.ensureListening();
      _ticker.start();
    }
  }

  Future<void> _go(HomePlace place) async {
    if (_enter.isAnimating) return;
    setState(() => _pressed = place);
    _enter.duration = _still ? _fade : _zoom;
    await _enter.forward(from: 0);
    if (!mounted) return;
    widget.onEnter(place);
    // Al ritorno sulla Home la mappa è di nuovo normale.
    _enter.value = 0;
    setState(() => _pressed = null);
  }

  HomePlace? _hit(HomeMapFit fit, Offset local) {
    for (final p in HomePlace.values) {
      if ((fit.placeAt(p) - local).distance < _hitRadius * fit.scale) return p;
    }
    return null;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _enter.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final ink = MapInk(
      fill: p.surface,
      line: p.textSecondary,
      accent: p.primary,
      gold: p.gold,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        // Spazio per le etichette più basse: cresce con il testo.
        final room = _labelRoom * MediaQuery.textScalerOf(context).scale(1);
        final fit = HomeMapFit(size, room: room);
        final focus = _pressed == null
            ? Alignment.center
            : _alignOf(fit.placeAt(_pressed!), size);
        return AnimatedBuilder(
          animation: _enter,
          builder: (context, child) {
            final v = Curves.easeIn.transform(_enter.value);
            return Opacity(
              opacity: 1 - v,
              child: _still
                  ? child
                  : Transform.scale(
                      scale: 1 + 0.8 * v,
                      alignment: focus,
                      child: child,
                    ),
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              MouseRegion(
                cursor: _hovered == null
                    ? MouseCursor.defer
                    : SystemMouseCursors.click,
                onHover: (e) {
                  final place = _hit(fit, e.localPosition);
                  if (place != _hovered) setState(() => _hovered = place);
                },
                onExit: (_) => setState(() => _hovered = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) {
                    final place = _hit(fit, d.localPosition);
                    if (place != null) _go(place);
                  },
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: HomeMapPainter(
                        time: _time,
                        ink: ink,
                        style: widget.style,
                        pressed: _pressed,
                        hovered: _hovered,
                        room: room,
                      ),
                    ),
                  ),
                ),
              ),
              MapLabels(fit: fit, onTap: _go, badges: widget.badges),
              // Riquadri invisibili per la guida di Lucien (passo 2).
              MapPlaceTargets(fit: fit),
            ],
          ),
        );
      },
    );
  }

  Alignment _alignOf(Offset o, Size s) => Alignment(
    s.width == 0 ? 0 : o.dx / s.width * 2 - 1,
    s.height == 0 ? 0 : o.dy / s.height * 2 - 1,
  );
}
