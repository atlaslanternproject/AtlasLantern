// Linea divisoria con parola al centro (es. "oppure").
import 'package:flutter/material.dart';
import '../../theme/atlas_spacing.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
class AtlasDivider extends StatelessWidget {
  /// Se manca: "oppure" / "or" (authOr) nella lingua dell'app.
  final String? text;
  const AtlasDivider({
    super.key,
    this.text,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: context.atlas.border,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2),
          child: Text(
            text ?? context.l10n.authOr,
            style: TextStyle(
              color: context.atlas.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: context.atlas.border,
          ),
        ),
      ],
    );
  }
}