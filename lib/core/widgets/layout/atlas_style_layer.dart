// Strato dello STILE dietro ai contenuti (Aspetto > Stile, 08/12/2026): segni fissi
// (pietra/pergamena, atlas_texture.dart) + scena animata dello stile (style_scenes/).
// - Leggero: un solo ticker, ridisegno al massimo 30 volte al secondo, solo di questo
//   strato (RepaintBoundary); fermo quando la pagina non si vede (TickerMode).
// - Se il dispositivo fatica la scena si ridisegna meno spesso (scene_governor.dart).
// - "Riduci animazioni" (Aspetto o dispositivo): scena disegnata una volta, ferma.
// - Mai tocchi: IgnorePointer.
// Classi (Q11-5): texture propria e bordi ai lati in class_decor/ (fermi).
// Per aggiungere uno stile: la scena nella mappa _scenes qui sotto.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_style.dart';
import 'atlas_texture.dart';
import 'class_decor/class_decor_layer.dart';
import 'style_scenes/scenes_a.dart';
import 'style_scenes/scenes_b.dart';
import 'style_scenes/scenes_c.dart';
import 'style_scenes/scene_governor.dart';
import 'style_scenes/scene_sorcerer.dart';
import 'style_scenes/scenes_base.dart';
import 'style_scenes/style_scene.dart';

/// Scena di ogni stile (creata una volta sola).
final Map<String, StyleScene> _scenes = {
  textureParchment: ParchmentScene(),
  textureStone: StoneScene(),
  styleBarbarian: BarbarianScene(),
  styleBard: BardScene(),
  styleCleric: ClericScene(),
  styleDruid: DruidScene(),
  styleFighter: FighterScene(),
  styleRogue: RogueScene(),
  styleWizard: WizardScene(),
  styleMonk: const MonkScene(),
  stylePaladin: PaladinScene(),
  styleRanger: RangerScene(),
  styleSorcerer: SorcererScene(),
  styleWarlock: WarlockScene(),
};

/// false = scene sempre ferme. Solo per le prove automatiche (test/flutter_test_config.dart):
/// una scena che si muove per sempre non lascerebbe mai "finire" le animazioni.
bool atlasSceneAnimation = true;


class AtlasStyleLayer extends StatelessWidget {
  const AtlasStyleLayer({super.key, required this.style});
  final String style;

  @override
  Widget build(BuildContext context) {
    final s = atlasStyleOf(style);
    final scene = _scenes[s.id];
    return IgnorePointer(
      child: Stack(fit: StackFit.expand, children: [
        AtlasTextureLayer(kind: s.texture),
        ClassDecorLayer(style: s.id), // Q11-5: texture e bordi della classe
        if (scene != null) _SceneView(scene: scene, extra: s.extra),
      ]),
    );
  }
}

class _SceneView extends StatefulWidget {
  const _SceneView({required this.scene, required this.extra});
  final StyleScene scene;
  final List<Color> extra;

  @override
  State<_SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<_SceneView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(sceneStillTime);
  Duration _last = Duration.zero;

  void _tick(Duration now) {
    // Intervallo dal regolatore: si allunga da solo se il dispositivo fatica.
    final gap = SceneGovernor.instance.gapMs > widget.scene.frameGapMs
        ? SceneGovernor.instance.gapMs
        : widget.scene.frameGapMs;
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
          painter: _ScenePainter(
            scene: widget.scene,
            extra: widget.extra,
            ink: context.atlas.textureInk,
            light: Theme.of(context).brightness == Brightness.light,
            time: _time,
          ),
        ),
      );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(
      {required this.scene, required this.extra, required this.ink, required this.light, required this.time})
      : super(repaint: time);
  final StyleScene scene;
  final List<Color> extra;
  final Color ink;
  final bool light;
  final ValueNotifier<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    scene.paint(canvas, size, time.value, ink, light, extra);
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene || old.ink != ink || old.light != light;
}
