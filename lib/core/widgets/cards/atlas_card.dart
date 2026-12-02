// Riquadro comune (superficie con bordo, angoli grandi) per moduli e pagine d'ingresso.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
class AtlasCard extends StatelessWidget {
  final Widget child;
  const AtlasCard({
    super.key,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(
        AtlasSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: context.atlas.surface,
        borderRadius: BorderRadius.circular(
          AtlasRadius.lg,
        ),
        border: Border.all(
          color: context.atlas.border,
        ),
      ),
      child: child,
    );
  }
}