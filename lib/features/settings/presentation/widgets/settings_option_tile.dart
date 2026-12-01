// Riga di scelta delle impostazioni (una tra più opzioni): lingua, poi dimensione
// del testo, tema, unità... Stesso aspetto delle card della modalità dei dadi
// (bordo azzurro e spunta quando è scelta), solo token del tema.
// Se cambia l'aspetto delle scelte: cambiarlo qui, vale per tutte le pagine.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_palette.dart';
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
                ? context.atlas.primary.withValues(alpha: 0.25)
                : context.atlas.surface,
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            border: Border.all(
              color: selected ? context.atlas.primary : context.atlas.border,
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
                        color: context.atlas.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AtlasSpacing.xs),
                      Text(
                        subtitle!,
                        style: text.bodyMedium
                            ?.copyWith(color: context.atlas.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: context.atlas.textPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
