import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
class AtlasDivider extends StatelessWidget {
  final String text;
  const AtlasDivider({
    super.key,
    this.text = "oppure",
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
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          child: Text(
            text,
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