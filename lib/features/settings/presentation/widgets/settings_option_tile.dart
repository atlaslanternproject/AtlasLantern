// Riga di scelta delle impostazioni (una tra più opzioni): lingua, poi dimensione
// del testo, tema, unità... Stesso aspetto delle card della modalità dei dadi
// (bordo azzurro e spunta quando è scelta), solo token del tema.
// Se cambia l'aspetto delle scelte: cambiarlo qui, vale per tutte le pagine.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_colors.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';

class SettingsOptionTile extends StatelessWidget {
  const SettingsOptionTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        child: Ink(
          padding: const EdgeInsets.all(AtlasSpacing.md),
          decoration: BoxDecoration(
            color: selected
                ? AtlasColors.primary.withValues(alpha: 0.25)
                : AtlasColors.card,
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            border: Border.all(
              color: selected ? AtlasColors.primary : AtlasColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        color: AtlasColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AtlasSpacing.xs),
                      Text(
                        subtitle!,
                        style: text.bodyMedium
                            ?.copyWith(color: AtlasColors.white54),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: AtlasColors.white),
            ],
          ),
        ),
      ),
    );
  }
}
