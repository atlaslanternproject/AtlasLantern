// AtlasMascot (Q11-2, 08/12/2026): Lucien, la mascotte. UNICO componente per
// mostrarlo in tutta l'app: si sceglie l'espressione (LucienMood) e la misura.
// Cosa fa da solo:
// - respira (su e giù di 3 px in 4 s, come il mockup);
// - cambia espressione in dissolvenza (180 ms), sempre fermo sul punto d'appoggio in basso;
// - disegna l'effetto dell'espressione (mascot_effects.dart);
// - con "Riduci animazioni" resta fermo (effetto visibile ma immobile);
// - palpebre e bocca SPERIMENTALI solo con l'interruttore sviluppatore.
// Le immagini si caricano già ridotte alla misura mostrata (meno memoria).
// Se il respiro è troppo forte: cambiare _breathPx; dissolvenza: _fade.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import 'lucien_mood.dart';
import 'mascot_effects.dart';
import 'mascot_live_face.dart';
import 'mascot_live_switch.dart';

const double _breathPx = 3;
const Duration _fade = Duration(milliseconds: 180);
const Duration _breath = Duration(seconds: 4);
const Duration _effectLoop = Duration(milliseconds: 1800);

/// false = Lucien fermo come con "Riduci animazioni". Lo spengono SOLO le prove
/// automatiche (test/flutter_test_config.dart), come atlasSceneAnimation.
bool atlasMascotAnimation = true;

class AtlasMascot extends ConsumerStatefulWidget {
  const AtlasMascot({super.key, this.mood = LucienMood.neutro, this.size = 160, this.talking = false});

  final LucienMood mood;
  final double size;

  /// true mentre il fumetto "parla" (serve solo alla bocca sperimentale).
  final bool talking;

  @override
  ConsumerState<AtlasMascot> createState() => _AtlasMascotState();
}

class _AtlasMascotState extends ConsumerState<AtlasMascot> with TickerProviderStateMixin {
  late final AnimationController _breathC = AnimationController(vsync: this, duration: _breath);
  late final AnimationController _loopC = AnimationController(vsync: this, duration: _effectLoop);
  late final AnimationController _popC = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  late final AnimationController _blinkC = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );
  Timer? _blinkTimer;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context) || !atlasMascotAnimation;
    if (_still) {
      _breathC.stop();
      _loopC.stop();
      _loopC.value = 0.5;
      _popC.value = 1;
    } else {
      if (!_breathC.isAnimating) _breathC.repeat();
      if (!_loopC.isAnimating) _loopC.repeat();
      if (_popC.value == 0) _popC.forward();
    }
  }

  @override
  void didUpdateWidget(AtlasMascot old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood && !_still) _popC.forward(from: 0);
  }

  void _scheduleBlink(bool live) {
    if (!live || _still) {
      _blinkTimer?.cancel();
      _blinkTimer = null;
      return;
    }
    _blinkTimer ??= Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (mounted) _blinkC.forward(from: 0).then((_) => mounted ? _blinkC.reverse() : null);
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _breathC.dispose();
    _loopC.dispose();
    _popC.dispose();
    _blinkC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mood = widget.mood;
    final palette = context.atlas;
    final live = ref.watch(mascotLiveFaceProvider) && hasLiveFace(mood);
    _scheduleBlink(live);
    final px = (widget.size * MediaQuery.devicePixelRatioOf(context)).round();
    final image = AnimatedSwitcher(
      duration: _still ? Duration.zero : _fade,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        // Ingrandimento dal punto d'appoggio in basso: Lucien non "salta" (09/12/2026).
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(a),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      ),
      child: Image.asset(
        mood.asset,
        key: ValueKey(mood),
        cacheWidth: px,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        fit: BoxFit.contain,
      ),
    );
    return Semantics(
      image: true,
      label: context.l10n.mascotLabel,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox.square(
            dimension: widget.size,
            child: AnimatedBuilder(
              animation: Listenable.merge([_breathC, _loopC, _popC, _blinkC]),
              builder: (context, child) {
                final b = Curves.easeInOut.transform(1 - (2 * _breathC.value - 1).abs());
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: MascotEffectsPainter(
                        effect: mood.effect,
                        t: _loopC.value,
                        pop: _popC.value,
                        palette: palette,
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, -_breathPx * b),
                      child: Transform.scale(
                        scale: 1 + 0.008 * b,
                        alignment: Alignment.bottomCenter,
                        child: live
                            ? CustomPaint(
                                foregroundPainter: MascotLiveFacePainter(
                                  mood: mood,
                                  blink: _blinkC.value,
                                  talk: widget.talking ? (2 * _loopC.value * 4 % 2 - 1).abs() : 0,
                                ),
                                child: child,
                              )
                            : child,
                      ),
                    ),
                  ],
                );
              },
              child: image,
            ),
          ),
        ),
      ),
    );
  }
}
