// Q11-5 (09/12/2026) — SIMBOLO GRANDE della classe in alto nelle pagine principali
// (intestazione senza freccia indietro: atlas_settings_header.dart). Si muove piano
// (disegni di class_symbols_a/b.dart, es. l'occhio del Warlock che si apre, si chiude e
// guarda); dentro due anelli come nel modello StileWarlock.
// - Leggero: un ticker, al massimo 30 disegni al secondo, meno se il dispositivo fatica
//   (scene_governor.dart); fermo con "Riduci animazioni" o pagina non visibile.
// - Bardo, Pietra, Pergamena e Nessuno: niente simbolo (Bardo approvato così).
// - Solo decorazione: escluso dalla lettura dello schermo, mai tocchi.
// Dimensione: classSymbolBadgeSize qui sotto.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../theme/atlas_palette.dart';
import '../layout/atlas_style_layer.dart' show atlasSceneAnimation;
import '../layout/atlas_texture.dart';
import '../layout/class_decor/class_decor_layer.dart';
import '../layout/style_scenes/scene_governor.dart';
import '../layout/style_scenes/style_scene.dart' show sceneStillTime;
import 'class_symbol.dart';

const double classSymbolBadgeSize = 56;

/// Simbolo dello stile scelto (vuoto se lo stile non ha un simbolo grande).
class ClassSymbolBadge extends StatelessWidget {
  const ClassSymbolBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final style = AtlasTextureScope.of(context);
    if (!hasClassDecor(style)) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox.square(
          dimension: classSymbolBadgeSize,
          child: _AnimatedSymbol(key: ValueKey(style), style: style),
        ),
      ),
    );
  }
}

class _AnimatedSymbol extends StatefulWidget {
  const _AnimatedSymbol({super.key, required this.style});
  final String style;

  @override
  State<_AnimatedSymbol> createState() => _AnimatedSymbolState();
}

class _AnimatedSymbolState extends State<_AnimatedSymbol> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(sceneStillTime);
  Duration _last = Duration.zero;

  void _tick(Duration now) {
    final gap = SceneGovernor.instance.gapMs > 33 ? SceneGovernor.instance.gapMs : 33;
    if ((now - _last).inMilliseconds < gap) return;
    _last = now;
    _time.value = sceneStillTime + now.inMicroseconds / 1000;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context) || !atlasSceneAnimation;
    if (still && _ticker.isActive) {
      _ticker.stop();
      _time.value = sceneStillTime;
    } else if (!still && !_ticker.isActive) {
      SceneGovernor.instance.ensureListening();
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          painter: _SymbolPainter(widget.style, context.atlas.primary, _time),
        ),
      );
}

class _SymbolPainter extends CustomPainter {
  _SymbolPainter(this.style, this.color, this.time) : super(repaint: time);
  final String style;
  final Color color;
  final ValueNotifier<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: .35);
    canvas.drawCircle(c, r - 1, ring);
    canvas.drawCircle(c, r * .78, ring..color = color.withValues(alpha: .2));
    paintClassSymbol(canvas, style, c, r * .55, time.value, color);
  }

  @override
  bool shouldRepaint(_SymbolPainter old) => old.style != style || old.color != color;
}
