// MODULO CONDIVISO — scena di Lucien a tutto schermo (estratta il 09/12/2026 dalla
// guida iniziale): il resto della pagina si scurisce, in basso Lucien con il suo
// fumetto. La usano la guida iniziale (lucien_guide.dart), le Novità (lucien_news.dart)
// e le guide delle pagine (guide/guide_overlay.dart, che scurisce da sé: dim false). Su schermi bassi o con il testo grande la scena scorre
// invece di uscire. Se Lucien è troppo grande: _mascotWide/_mascotPhone.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';

const double _mascotWide = 200;
const double _mascotPhone = 140;

class LucienScene extends StatelessWidget {
  const LucienScene({super.key, required this.mood, required this.bubble, this.dim = true, this.atTop = false});

  final LucienMood mood;

  /// Il fumetto (AtlasSpeechBubble) con testo e pulsanti.
  final Widget bubble;

  /// true = sfondo scurito (scrim del tema); false = trasparente (lo scurisce chi la usa).
  final bool dim;

  /// true = Lucien in alto (quando l'elemento evidenziato è nella metà bassa).
  final bool atTop;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final wide = MediaQuery.sizeOf(context).width >= AtlasLayout.tabletMinWidth;
    return Material(
      color: dim ? p.scrim : p.scrim.withValues(alpha: 0),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            reverse: !atTop,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Align(
                alignment: atTop ? Alignment.topCenter : Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AtlasLayout.formMaxWidth + 120),
                  child: Padding(
                    padding: const EdgeInsets.all(AtlasSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AtlasMascot(mood: mood, size: wide ? _mascotWide : _mascotPhone, talking: true),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: AtlasSpacing.lg),
                            child: bubble,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
