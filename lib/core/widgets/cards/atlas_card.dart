// Riquadro comune (superficie con bordo, angoli grandi) per moduli e pagine d'ingresso.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
class AtlasCard extends StatelessWidget {
  final Widget child;

  /// Margine interno (di solito quello grande; AtlasStatTiles lo riduce sul telefono).
  final EdgeInsetsGeometry padding;
  const AtlasCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtlasSpacing.lg),
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.zero,
      padding: padding,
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