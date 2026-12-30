// CREAZIONE — riquadro del ritratto (disegno "crea-aspetto"): la cornice ornata
// (creation_ornate_frame.dart) con, per ora, l'icona della classe. "Carica un ritratto" e "Componi
// lo sprite a pezzi" si vedono "in arrivo": dipendono dallo spazio per le immagini e dai disegni
// dei pezzi (30/12/2026). Nessuna immagine creata con l'AI.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import 'creation_ornate_frame.dart';

class CreationPortrait extends StatelessWidget {
  const CreationPortrait({super.key, required this.cls});

  final CompendiumEntry? cls;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    Widget soon(Key key, String icon, String text) => OutlinedButton.icon(
          key: key,
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
          onPressed: () => showComingSoon(context),
          icon: AtlasIcon(icon),
          label: Text(l10n.creationSoonLabel(text), textAlign: TextAlign.center),
        );
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: CreationOrnateFrame(cls: cls),
        ),
        const SizedBox(height: AtlasSpacing.md),
        soon(const Key('creation-portrait'), AtlasIcons.setPortrait, l10n.creationPortrait),
        const SizedBox(height: AtlasSpacing.sm),
        soon(const Key('creation-sprite'), AtlasIcons.comingSoon, l10n.creationSprite),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.creationSpriteHint, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ]),
    );
  }
}
