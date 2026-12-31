// IMMAGINI CARICATE DA CHI GIOCA viste in grande, componente UNICO (31/12/2026, richiesta di Yato):
// ritratto del personaggio e foto del profilo. Non serve per le icone e i disegni dell'app.
// - [AtlasZoomableImage]: rende toccabile [child]; senza immagine (null o non caricabile, es. senza
//   rete e mai vista su questo dispositivo) non si apre niente;
// - [showAtlasImage]: apre il visore da un altro tocco (fogli della scheda in PDF);
// - il visore: due dita, rotella o doppio tocco per ingrandire; si chiude con la X, toccando fuori,
//   con Esc o con il tasto indietro. Con "Riduci animazioni" si apre senza movimento.
// Se l'ingrandimento è troppo o poco: [_maxZoom] e [_tapZoom]. Grandezza: AtlasLayout.imageViewerMax.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';

const double _maxZoom = 4;
const double _tapZoom = 2;
const Duration _openTime = Duration(milliseconds: 220);

/// Apre [image] in grande; se non si carica non si apre niente.
Future<void> showAtlasImage(BuildContext context, ImageProvider image, {required String label}) async {
  var loaded = true;
  await precacheImage(image, context, onError: (_, _) => loaded = false);
  if (!loaded || !context.mounted) return;
  final still = MediaQuery.disableAnimationsOf(context);
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.imageClose,
    barrierColor: context.atlas.background.withValues(alpha: .94),
    transitionDuration: still ? Duration.zero : _openTime,
    transitionBuilder: (_, a, _, child) {
      final curve = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(opacity: curve, child: ScaleTransition(scale: Tween(begin: .85, end: 1.0).animate(curve), child: child));
    },
    pageBuilder: (_, _, _) => _ImageViewer(image: image, label: label),
  );
}

class AtlasZoomableImage extends StatelessWidget {
  const AtlasZoomableImage({super.key, required this.image, required this.label, required this.child, this.circle = false});

  /// null = nessuna immagine caricata: resta solo [child].
  final ImageProvider? image;

  /// Che cos'è, per i lettori di schermo (es. "Ritratto").
  final String label;
  final Widget child;

  /// La zona da toccare è tonda (foto del profilo).
  final bool circle;

  Future<void> _open(BuildContext context, ImageProvider image) => showAtlasImage(context, image, label: label);

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    if (image == null) return child;
    return Semantics(
      container: true,
      button: true,
      image: true,
      label: context.l10n.imageOpenLarge(label),
      onTap: () => _open(context, image),
      excludeSemantics: true,
      child: Stack(children: [
        child,
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: const Key('image-open'),
              customBorder: circle ? const CircleBorder() : null,
              borderRadius: circle ? null : BorderRadius.circular(AtlasRadius.lg),
              onTap: () => _open(context, image),
            ),
          ),
        ),
      ]),
    );
  }
}

class _ImageViewer extends StatefulWidget {
  const _ImageViewer({required this.image, required this.label});

  final ImageProvider image;
  final String label;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> with SingleTickerProviderStateMixin {
  final _zoom = TransformationController();
  late final AnimationController _move;
  Animation<Matrix4>? _path;
  Offset _tapped = Offset.zero;

  @override
  void initState() {
    super.initState();
    _move = AnimationController(vsync: this, duration: _openTime)..addListener(() => _zoom.value = _path!.value);
  }

  @override
  void dispose() {
    _move.dispose();
    _zoom.dispose();
    super.dispose();
  }

  /// Doppio tocco: ingrandisce nel punto toccato, poi torna alla grandezza di partenza.
  void _toggle() {
    final end = Matrix4.identity();
    if (_zoom.value.getMaxScaleOnAxis() < 1.05) {
      end
        ..translateByDouble(_tapped.dx * (1 - _tapZoom), _tapped.dy * (1 - _tapZoom), 0, 1)
        ..scaleByDouble(_tapZoom, _tapZoom, 1, 1);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _zoom.value = end;
      return;
    }
    _path = Matrix4Tween(begin: _zoom.value, end: end).animate(CurvedAnimation(parent: _move, curve: Curves.easeOutCubic));
    _move.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.of(context).pop();
    return LayoutBuilder(builder: (context, box) {
      final side = math.min(AtlasLayout.imageViewerMax, box.biggest.shortestSide - 2 * AtlasSpacing.md);
      final tall = math.min(AtlasLayout.imageViewerMax, box.maxHeight - 2 * (AtlasLayout.minTouchTarget + AtlasSpacing.md));
      return Stack(children: [
        InteractiveViewer(
          transformationController: _zoom,
          minScale: 1,
          maxScale: _maxZoom,
          onInteractionStart: (_) => _move.stop(),
          child: Stack(fit: StackFit.expand, children: [
            GestureDetector(key: const Key('image-outside'), behavior: HitTestBehavior.opaque, onTap: close, excludeFromSemantics: true),
            Center(
              child: GestureDetector(
                key: const Key('image-large'),
                onTap: () {},
                onDoubleTapDown: (d) => _tapped = _zoom.toScene((context.findRenderObject()! as RenderBox).globalToLocal(d.globalPosition)),
                onDoubleTap: _toggle,
                excludeFromSemantics: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: side, maxHeight: tall),
                  // Allargata fino al riquadro anche se il file è più piccolo.
                  child: FittedBox(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AtlasRadius.md),
                      child: Image(image: widget.image, semanticLabel: widget.label, filterQuality: FilterQuality.high, gaplessPlayback: true),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(AtlasSpacing.sm),
              child: Material(
                color: context.atlas.surface,
                shape: const CircleBorder(),
                child: IconButton(
                  key: const Key('image-close'),
                  autofocus: true,
                  constraints: const BoxConstraints(minWidth: AtlasLayout.minTouchTarget, minHeight: AtlasLayout.minTouchTarget),
                  tooltip: context.l10n.imageClose,
                  icon: Icon(Icons.close, color: context.atlas.textPrimary),
                  onPressed: close,
                ),
              ),
            ),
          ),
        ),
      ]);
    });
  }
}
