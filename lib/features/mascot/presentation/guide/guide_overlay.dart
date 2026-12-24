// Guide di Lucien — LO STRATO SOPRA LA PAGINA (09/12/2026). Per ogni passo: il resto
// della pagina si scurisce, l'elemento del passo (GuideTarget) resta chiaro dentro un
// riquadro luminoso (anche più elementi insieme), Lucien parla nel fumetto. Prove del
// 09/12/2026: il fumetto va nella striscia libera più alta tra gli elementi illuminati
// (guide_layout.dart), così non copre mai ciò di cui parla. Pulsanti di ogni passo: "Salta" (segna vista, 24/12/2026), "Non mostrare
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
import 'guide_layout.dart';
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
  List<Rect> _holes = const [];

  @override
  void initState() {
    super.initState();
    _show(0);
  }

  // Porta l'elemento del passo sullo schermo (se la pagina scorre) e poi lo misura.
  void _show(int step) {
    setState(() => _step = step);
    final targets = widget.steps[step].targets;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ctx = targets.isEmpty ? null : guideTargetContext(targets.last);
      if (ctx != null && ctx.mounted) await Scrollable.ensureVisible(ctx, alignment: .3);
      _measure();
    });
  }

  void _measure() {
    if (!mounted) return;
    final area = _area.currentContext?.findRenderObject() as RenderBox?;
    final rects = area == null
        ? const <Rect>[]
        : [for (final t in widget.steps[_step].targets) ?guideTargetRect(t, area)?.inflate(_pad)];
    if (!_sameRects(rects, _holes)) setState(() => _holes = rects);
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
        // Striscia libera dove mettere il fumetto (Lucien resta sempre in basso).
        // Nessuna striscia abbastanza alta: il fumetto va dalla parte opposta agli elementi.
        final column = bubbleColumn(box.maxWidth, box.maxHeight, lucienFrameWidth);
        final zone = bubbleZone(_holes, box.maxHeight, column: column);
        // Lucien non si sposta mai: se coprirebbe un elemento illuminato, diventa trasparente.
        final lucien = lucienRect(column, lucienSceneSize(MediaQuery.sizeOf(context).width), AtlasSpacing.md);
        final mascotFaded = _holes.any((h) => h.overlaps(lucien));
        final center = _holes.isEmpty ? 0.0 : _holes.map((h) => h.center.dy).reduce((a, b) => a + b) / _holes.length;
        final atTop = zone == null ? center > box.maxHeight / 2 : zone.bottom < box.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: CustomPaint(
                painter: SpotlightPainter(holes: _holes, radius: AtlasRadius.md, scrim: p.scrim, glow: p.primary),
              ),
            ),
            LucienScene(
              mood: step.mood,
              dim: false,
              atTop: atTop,
              bubbleTop: atTop ? zone?.top : null,
              bubbleMaxHeight: zone == null || _holes.isEmpty ? null : zone.height,
              mascotFaded: mascotFaded,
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

bool _sameRects(List<Rect> a, List<Rect> b) =>
    a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);
