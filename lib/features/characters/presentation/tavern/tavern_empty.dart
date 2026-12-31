// TAVERNA — quando è vuota (disegno "taverna-vuota", 31/12/2026): Lucien, una frase, "Nuovo
// personaggio" e, con la creazione guidata aperta, "Personaggi pronti".
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../../core/widgets/mascot/lucien_mood.dart';

/// Misura di Lucien (se troppo grande: cambiare qui).
const double _lucienSize = 136;

class TavernEmpty extends StatelessWidget {
  const TavernEmpty({super.key, required this.newButton, this.onReady});

  /// Il pulsante "Nuovo personaggio" della pagina.
  final Widget newButton;

  /// Apre i personaggi pronti; null = non disponibili.
  final VoidCallback? onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AtlasLayout.formMaxWidth),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: AtlasSpacing.xl),
          const Center(child: AtlasMascot(mood: LucienMood.saluta, size: _lucienSize)),
          const SizedBox(height: AtlasSpacing.md),
          Text(l10n.characterEmptyTitle, textAlign: TextAlign.center, style: AtlasText.sectionTitle.withTitleFont(context).copyWith(color: p.textPrimary)),
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.characterEmptyBody, textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.textSecondary)),
          const SizedBox(height: AtlasSpacing.md),
          newButton,
          if (onReady != null) ...[
            const SizedBox(height: AtlasSpacing.sm2),
            FilledButton(
              key: const Key('characters-ready'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AtlasPrimaryButton.height),
                backgroundColor: p.surface,
                foregroundColor: p.textPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
              ),
              onPressed: onReady,
              child: Text(l10n.creationMethodReady, style: AtlasText.button),
            ),
          ],
        ]),
      ),
    );
  }
}
