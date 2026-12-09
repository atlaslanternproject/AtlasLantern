// MODULO CONDIVISO — riscontro di "si può cliccare" sul computer (correzioni del
// 09/12/2026, punto 2). Avvolge un elemento toccabile (che ha già il suo InkWell o
// pulsante) e aggiunge:
// - puntatore a mano al passaggio del mouse;
// - alone del colore dello stile (o [color]) e leggero ingrandimento, in 150 ms;
// - contorno ben visibile quando l'elemento si raggiunge con il tasto Tab.
// Con "Riduci animazioni" niente ingrandimento: solo alone e contorno, senza transizione.
// Per schiarire l'etichetta usare [builder] (riceve `attivo` = mouse sopra o Tab).
// Se l'ingrandimento taglia i vicini: abbassare [scale]. Misure in AtlasHoverStyle.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';

class AtlasHoverStyle {
  AtlasHoverStyle._();

  /// Durata della transizione (punto 2 delle correzioni: 150 ms).
  static const Duration duration = Duration(milliseconds: 150);

  /// Ingrandimento al passaggio del mouse.
  static const double scale = 1.03;

  /// Spessore e distanza del contorno della tastiera.
  static const double focusWidth = 2;
  static const double focusGap = 3;

  /// Ampiezza dell'alone.
  static const double glowBlur = 18;
}

class AtlasHover extends StatefulWidget {
  const AtlasHover({
    super.key,
    this.child,
    this.builder,
    this.color,
    this.radius = 16,
    this.scale = AtlasHoverStyle.scale,
    this.circle = false,
  }) : assert(child != null || builder != null);

  final Widget? child;

  /// In alternativa a [child]: costruisce il contenuto sapendo se è attivo.
  final Widget Function(BuildContext context, bool active)? builder;

  /// Colore dell'alone e del contorno (di base: colore principale dello stile).
  final Color? color;

  /// Arrotondamento degli angoli dell'elemento (per alone e contorno).
  final double radius;
  final double scale;

  /// Elemento rotondo (luoghi della mappa, pulsanti a icona).
  final bool circle;

  @override
  State<AtlasHover> createState() => _AtlasHoverState();
}

class _AtlasHoverState extends State<AtlasHover> {
  bool _hover = false;
  bool _focus = false;

  bool get _keyboard => FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.atlas.primary;
    final still = MediaQuery.disableAnimationsOf(context);
    final focused = _focus && _keyboard;
    final active = _hover || focused;
    final shape = widget.circle
        ? const CircleBorder()
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.radius));
    final content = widget.builder?.call(context, active) ?? widget.child!;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (f) => setState(() => _focus = f),
        child: AnimatedScale(
          scale: _hover && !still ? widget.scale : 1,
          duration: still ? Duration.zero : AtlasHoverStyle.duration,
          child: AnimatedContainer(
            duration: still ? Duration.zero : AtlasHoverStyle.duration,
            decoration: ShapeDecoration(
              shape: shape,
              shadows: [
                if (active) BoxShadow(color: color.withValues(alpha: .45), blurRadius: AtlasHoverStyle.glowBlur),
              ],
            ),
            child: Stack(
              fit: StackFit.passthrough, // il contenuto riceve le stesse misure di prima (card a tutta larghezza)
              clipBehavior: Clip.none,
              children: [
                content,
                if (focused)
                  Positioned.fill(
                    left: -AtlasHoverStyle.focusGap,
                    top: -AtlasHoverStyle.focusGap,
                    right: -AtlasHoverStyle.focusGap,
                    bottom: -AtlasHoverStyle.focusGap,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: _outline(shape, color),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Contorno della tastiera: stessa forma, angoli un po' più larghi per la distanza.
  ShapeBorder _outline(OutlinedBorder shape, Color color) {
    final side = BorderSide(color: color, width: AtlasHoverStyle.focusWidth);
    if (widget.circle) return CircleBorder(side: side);
    return RoundedRectangleBorder(
      side: side,
      borderRadius: BorderRadius.circular(widget.radius + AtlasHoverStyle.focusGap),
    );
  }
}
