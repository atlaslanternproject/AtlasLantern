// MODULO CONDIVISO — scena di Lucien a tutto schermo (estratta il 09/12/2026 dalla
// guida iniziale): il resto della pagina si scurisce, in basso Lucien con il suo
// fumetto. La usano la guida iniziale (lucien_guide.dart), le Novità (lucien_news.dart),
// le domande frequenti (lucien_faq.dart) e le guide delle pagine (guide/guide_overlay.dart,
// che scurisce da sé: dim false).
// Lucien sta SEMPRE nello stesso punto, in basso a sinistra (correzione del 09/12/2026:
// prima con [atTop] saliva in alto). Con [atTop] sale solo il fumetto, Lucien resta giù.
// Su schermi bassi o con il testo grande il fumetto scorre invece di uscire.
// Guide (prove del 09/12/2026): [bubbleTop] e [bubbleMaxHeight] tengono il fumetto nella
// striscia libera tra gli elementi illuminati (guide/guide_layout.dart).
// Se Lucien è troppo grande: _mascotWide/_mascotPhone.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';

const double _mascotWide = 200;
const double _mascotPhone = 140;

/// Opacità di Lucien quando è trasparente (sopra un elemento illuminato).
const double _fadedOpacity = 0.3;

/// Larghezza massima della cornice di Lucien e del fumetto (al centro della finestra).
const double lucienFrameWidth = AtlasLayout.formMaxWidth + 120;

/// Misura di Lucien nella scena per una finestra larga [width].
double lucienSceneSize(double width) => width >= AtlasLayout.tabletMinWidth ? _mascotWide : _mascotPhone;

class LucienScene extends StatelessWidget {
  const LucienScene({
    super.key,
    required this.mood,
    required this.bubble,
    this.dim = true,
    this.atTop = false,
    this.bubbleTop,
    this.bubbleMaxHeight,
    this.mascotFaded = false,
  });

  final LucienMood mood;

  /// Il fumetto (AtlasSpeechBubble) con testo e pulsanti.
  final Widget bubble;

  /// true = sfondo scurito (scrim del tema); false = trasparente (lo scurisce chi la usa).
  final bool dim;

  /// true = fumetto in alto (quando l'elemento evidenziato è nella metà bassa). Lucien NON si sposta.
  final bool atTop;

  /// Con [atTop]: distanza dall'alto del fumetto (null = 0).
  final double? bubbleTop;

  /// Altezza massima del fumetto (oltre scorre); null = nessun limite.
  final double? bubbleMaxHeight;

  /// true = Lucien trasparente: la guida lo schiarisce se coprirebbe un elemento illuminato
  /// (lui non si sposta mai; decisione del 09/12/2026, DA-CONFERMARE 34).
  final bool mascotFaded;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final size = lucienSceneSize(MediaQuery.sizeOf(context).width);
    final bubble = bubbleMaxHeight == null
        ? this.bubble
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: bubbleMaxHeight!),
            child: SingleChildScrollView(child: this.bubble),
          );
    final figure = AtlasMascot(key: const Key('lucien-scene-mascot'), mood: mood, size: size, talking: true);
    // Trasparente: si vede l'elemento illuminato sotto. Se si vede troppo poco: _fadedOpacity.
    final mascot = mascotFaded ? IgnorePointer(child: Opacity(opacity: _fadedOpacity, child: figure)) : figure;
    // Stessa cornice (larghezza massima e margini) per Lucien e per il fumetto.
    Widget frame(Alignment a, Widget child) => Align(
          alignment: a,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: lucienFrameWidth),
            child: Padding(padding: const EdgeInsets.all(AtlasSpacing.md), child: child),
          ),
        );
    return Material(
      color: dim ? p.scrim : p.scrim.withValues(alpha: 0),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            if (!atTop) {
              return SingleChildScrollView(
                reverse: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: frame(
                    Alignment.bottomCenter,
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      mascot,
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AtlasSpacing.lg),
                          // Mai più alto della finestra: il testo scorre dentro il fumetto, dall'inizio.
                          child: bubbleMaxHeight != null
                              ? bubble
                              : ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: box.maxHeight - AtlasSpacing.lg - 2 * AtlasSpacing.md,
                                  ),
                                  child: SingleChildScrollView(child: this.bubble),
                                ),
                        ),
                      ),
                    ]),
                  ),
                ),
              );
            }
            return Stack(children: [
              Positioned.fill(
                child: frame(Alignment.bottomCenter, Row(children: [mascot, const Spacer()])),
              ),
              if (bubbleTop == null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: size + AtlasSpacing.md,
                  child: SingleChildScrollView(child: frame(Alignment.topCenter, bubble)),
                )
              else
                Positioned(left: 0, right: 0, top: bubbleTop, child: frame(Alignment.topCenter, bubble)),
            ]);
          },
        ),
      ),
    );
  }
}
