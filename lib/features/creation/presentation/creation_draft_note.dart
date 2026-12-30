// CREAZIONE — "Bozza salvata automaticamente" con la spunta verde (disegni "crea-*"), e dove sta.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';

class CreationDraftNote extends StatelessWidget {
  const CreationDraftNote({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.check, size: 18, color: p.success),
      const SizedBox(width: AtlasSpacing.sm),
      Expanded(child: Text(context.l10n.creationDraftNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary))),
    ]);
  }
}
