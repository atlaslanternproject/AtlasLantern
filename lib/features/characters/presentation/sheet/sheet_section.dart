// PERSONAGGI — riquadro UNICO delle sezioni della scheda (F5.3, 22/12/2026): Dati del
// personaggio, Borsa, Carico, Inventario, Riposi. Stesso aspetto delle card delle
// impostazioni (superficie, bordo, angoli md); titolo con icona e, a destra, un
// comando facoltativo ([action], es. "Modifica"). Se cambia l'aspetto: cambiarlo qui.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';

class SheetSection extends StatelessWidget {
  const SheetSection({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.action,
  });

  final Widget icon;
  final String title;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    // Material (non un riquadro colorato): così interruttori e righe toccabili dentro
    // mostrano l'effetto del tocco.
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        side: BorderSide(color: p.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AtlasSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconTheme(
                  data: IconThemeData(color: p.primary),
                  child: icon,
                ),
                const SizedBox(width: AtlasSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AtlasText.optionTitle.copyWith(
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: AtlasSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}
