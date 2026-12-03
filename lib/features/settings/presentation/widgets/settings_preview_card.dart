// Anteprima dal vivo in cima ad Aspetto e Accessibilità (03/12/2026): un piccolo
// pezzo di app (sfondo con texture, card, testo, risultato di un dado) disegnato
// con le scelte ATTUALI (tema, carattere, dimensione del testo, texture): cambia
// appena si tocca un'opzione. Testi d'esempio fissi, scritti a mano (traduzioni).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/layout/atlas_background.dart';

class SettingsPreviewCard extends StatelessWidget {
  const SettingsPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: l10n.previewLabel,
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            border: Border.all(color: context.atlas.border),
          ),
          child: AtlasBackground(
            fillPage: false,
            child: Padding(
              padding: const EdgeInsets.all(AtlasSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.previewTitle,
                      style: AtlasText.sectionTitle
                          .withTitleFont(context)
                          .copyWith(color: context.atlas.textPrimary)),
                  const SizedBox(height: AtlasSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AtlasSpacing.sm2),
                    decoration: BoxDecoration(
                      color: context.atlas.surface,
                      borderRadius: BorderRadius.circular(AtlasRadius.sm),
                      border: Border.all(color: context.atlas.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.previewCardTitle,
                                  style: text.titleMedium?.copyWith(
                                      color: context.atlas.textPrimary,
                                      fontWeight: FontWeight.w600)),
                              Text(l10n.previewCardBody,
                                  style: text.bodySmall
                                      ?.copyWith(color: context.atlas.textMuted)),
                            ],
                          ),
                        ),
                        Text('18',
                            style: AtlasText.sectionTitle.copyWith(color: context.atlas.gold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
