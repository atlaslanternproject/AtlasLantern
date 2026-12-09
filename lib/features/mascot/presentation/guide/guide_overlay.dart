// Guide di Lucien — LO STRATO SOPRA LA PAGINA (09/12/2026). Per ogni passo: il resto
// della pagina si scurisce, l'elemento del passo (GuideTarget) resta chiaro dentro un
// riquadro luminoso, Lucien parla nel fumetto (in basso, o in alto se l'elemento è
// nella metà bassa). Pulsanti di ogni passo: "Salta" (chiude per ora), "Non mostrare
// più", "Rivedi la guida di questa pagina" (dal secondo passo: si riparte dal primo) e
// "Avanti"/fine. Testi fissi: guide_steps.dart. Se il riquadro è storto: _pad.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../lucien_scene.dart';
import 'guide_steps.dart';
import 'guide_target.dart';
import 'spotlight_painter.dart';

/// Margine del riquadro luminoso intorno all'elemento.
const double _pad = 8;

class GuideOverlay extends StatefulWidget {
  const GuideOverlay({
    super.key,
    required this.steps,
    required this.onSkip,
    required this.onNever,
    required this.onDone,
    this.doneLabel,
  });

  final List<GuideStep> steps;
  final VoidCallback onSkip;
  final VoidCallback onNever;
  final VoidCallback onDone;

  /// Testo dell'ultimo pulsante (di base "Ho capito").
  final String? doneLabel;

  @override
  State<GuideOverlay> createState() => _GuideOverlayState();
}

class _GuideOverlayState extends State<GuideOverlay> {
  final _area = GlobalKey();
  int _step = 0;
  Rect? _hole;

  @override
  void initState() {
    super.initState();
    _show(0);
  }

  // Porta l'elemento del passo sullo schermo (se la pagina scorre) e poi lo misura.
  void _show(int step) {
    setState(() => _step = step);
    final target = widget.steps[step].target;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ctx = target == null ? null : guideTargetContext(target);
      if (ctx != null && ctx.mounted) await Scrollable.ensureVisible(ctx, alignment: .3);
      _measure();
    });
  }

  void _measure() {
    if (!mounted) return;
    final area = _area.currentContext?.findRenderObject() as RenderBox?;
    final target = widget.steps[_step].target;
    final rect = area == null || target == null ? null : guideTargetRect(target, area)?.inflate(_pad);
    if (rect != _hole) setState(() => _hole = rect);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final step = widget.steps[_step];
    final last = _step == widget.steps.length - 1;
    final n = widget.steps.length;
    // Se la finestra cambia misura l'elemento si sposta: si rimisura dopo il disegno.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return LayoutBuilder(
      key: _area,
      builder: (context, box) {
        // Elemento nella metà bassa: il fumetto sale (Lucien resta sempre in basso).
        final atTop = _hole != null && _hole!.center.dy > box.maxHeight / 2;
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: CustomPaint(
                painter: SpotlightPainter(hole: _hole, radius: AtlasRadius.md, scrim: p.scrim, glow: p.primary),
              ),
            ),
            LucienScene(
              mood: step.mood,
              dim: false,
              atTop: atTop,
              bubble: AtlasSpeechBubble(
                key: ValueKey(_step),
                tailLeft: !atTop,
                speaker: l10n.mascotName,
                text: step.text(l10n),
                footer: n > 1
                    ? Text(l10n.guideStepOf(_step + 1, n), style: AtlasText.subtitle.copyWith(color: p.textSecondary))
                    : null,
                actions: [
                  Wrap(
                    spacing: AtlasSpacing.xs,
                    alignment: WrapAlignment.end,
                    children: [
                      TextButton(
                        key: const Key('guide-skip'),
                        onPressed: widget.onSkip,
                        child: Text(l10n.pageGuideSkip),
                      ),
                      TextButton(
                        key: const Key('guide-never'),
                        onPressed: widget.onNever,
                        child: Text(l10n.pageGuideNever),
                      ),
                      if (_step > 0)
                        TextButton(
                          key: const Key('guide-replay'),
                          onPressed: () => _show(0),
                          child: Text(l10n.pageGuideReplay),
                        ),
                      AtlasPopupButton(
                        key: const Key('guide-next'),
                        text: last ? (widget.doneLabel ?? l10n.pageGuideDone) : l10n.guideNext,
                        onPressed: last ? widget.onDone : () => _show(_step + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
