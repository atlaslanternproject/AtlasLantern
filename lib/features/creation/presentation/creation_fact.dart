// CREAZIONE — un dato breve della voce scelta ("Dado Vita d6", "Intelligenza"), nel riquadro
// arrotondato dei disegni "crea-*" (30/12/2026); [star] = la caratteristica primaria della classe.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import 'creation_theme.dart';

class CreationFact extends StatelessWidget {
  const CreationFact(this.text, {super.key, this.star = false});

  final String text;
  final bool star;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.xs),
      decoration: BoxDecoration(color: creationSoft(p), borderRadius: BorderRadius.circular(AtlasRadius.md), border: Border.all(color: p.border)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (star) ...[Icon(Icons.star_outline, size: 16, color: p.textPrimary), const SizedBox(width: AtlasSpacing.xs)],
        Flexible(child: Text(text, style: AtlasText.subtitle.copyWith(color: p.textPrimary))),
      ]),
    );
  }
}
