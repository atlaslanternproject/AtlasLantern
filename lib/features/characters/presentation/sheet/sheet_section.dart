// PERSONAGGI — riquadro UNICO delle sezioni della scheda (F5.3, 22/12/2026): Dati del
// personaggio, Borsa, Carico, Inventario, Riposi. Stesso aspetto delle card delle
// impostazioni (superficie, bordo, angoli md); titolo con icona e, a destra, un
// comando facoltativo ([action], es. "Modifica"; nelle righe strette va sotto il titolo,
// AtlasLayout.isCramped). Se cambia l'aspetto: cambiarlo qui.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';

class SheetSection extends StatelessWidget {
  const SheetSection({super.key, required this.icon, required this.title, required this.children, this.action});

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
            LayoutBuilder(
              builder: (context, box) {
                final cramped = AtlasLayout.isCramped(box.maxWidth, MediaQuery.textScalerOf(context).scale(1));
                final head = Row(
                  children: [
                    IconTheme(
                      data: IconThemeData(color: p.primary),
                      child: icon,
                    ),
                    const SizedBox(width: AtlasSpacing.sm),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(title, style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
                      ),
                    ),
                    if (!cramped) ?action,
                  ],
                );
                if (!cramped || action == null) return head;
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [head, action!]);
              },
            ),
            const SizedBox(height: AtlasSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}
