// SCHEDA — il riquadro semplice dei disegni (30/12/2026): fondo delle card, bordo e margini
// stretti; [title] facoltativo in Cinzel con l'icona, come sul computer. Le sezioni con un comando
// a destra usano invece sheet_section.dart.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';

class SheetCard extends StatelessWidget {
  const SheetCard({super.key, required this.child, this.title, this.icon, this.trailing, this.dense = false});

  final Widget child;
  final String? title;
  final Widget? icon;

  /// A destra del titolo.
  final Widget? trailing;

  /// Senza margine sopra e sotto: righe già alte 48.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
      child: Padding(
        padding: dense ? const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2) : const EdgeInsets.all(AtlasSpacing.sm2),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (title != null) ...[
            Row(children: [
              if (icon != null) ...[IconTheme(data: IconThemeData(color: p.primary), child: icon!), const SizedBox(width: AtlasSpacing.sm)],
              Expanded(child: Semantics(header: true, child: Text(title!, style: AtlasText.optionTitle.withTitleFont(context).copyWith(color: p.textPrimary)))),
              ?trailing,
            ]),
            const SizedBox(height: AtlasSpacing.sm),
          ],
          child,
        ]),
      ),
    );
  }
}
