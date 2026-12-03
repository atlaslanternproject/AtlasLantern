// Card di UNA modalità di tiro (Manuale / Automatico) in Impostazioni → Gameplay:
// icona, titolo, descrizione e spunta; la scelta attiva ha bordo e alone colorati.
// [glow] = intensità dell'alone (0–1) che arriva dall'animazione di dice_mode_selector.dart.
// Colori, spazi, angoli e testi dai token del tema.
import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';

class DiceModeTile extends StatelessWidget {
  const DiceModeTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.glow,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final double glow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      // Etichetta per i lettori di schermo: titolo + descrizione (03/12/2026).
      label: "$title. $description",
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AtlasSpacing.md),
          decoration: BoxDecoration(
            color: selected
                ? context.atlas.primary.withValues(alpha: 0.25)
                : context.atlas.surface,
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            border: Border.all(
              color: selected ? context.atlas.primary : context.atlas.border,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: context.atlas.primary.withValues(alpha: glow),
                      blurRadius: 18, // alone della scelta attiva
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, color: context.atlas.textPrimary, size: 30),
              const SizedBox(width: AtlasSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AtlasText.optionTitle.copyWith(color: context.atlas.textPrimary),
                    ),
                    const SizedBox(height: AtlasSpacing.sm),
                    Text(description, style: TextStyle(color: context.atlas.textSecondary)),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: context.atlas.textPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
