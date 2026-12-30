// CREAZIONE — una delle quattro strade (disegno "crea-metodo", 30/12/2026): icona del proprietario,
// titolo Cinzel, spiegazione e freccia. Solo per la pagina "Crea personaggio": le card delle
// impostazioni (AtlasSettingsCard) restano com'erano.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/common/atlas_hover.dart';
import '../../../core/widgets/icons/atlas_icon.dart';

/// Lato dell'icona.
const double _iconSize = 32;

class CreationMethodCard extends StatelessWidget {
  const CreationMethodCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});

  /// Una costante di [AtlasIcons].
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return AtlasHover(
      radius: AtlasRadius.md,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(AtlasRadius.md), border: Border.all(color: p.border)),
            child: Row(children: [
              AtlasIcon(icon, color: p.primary, size: _iconSize),
              const SizedBox(width: AtlasSpacing.md),
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
                  Text(subtitle, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                ]),
              ),
              const SizedBox(width: AtlasSpacing.sm),
              Icon(Icons.chevron_right, color: p.textMuted),
            ]),
          ),
        ),
      ),
    );
  }
}
