// Sfondo a sfumatura comune delle pagine, colori dal tema.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
class AtlasBackground extends StatelessWidget {
  final Widget child;
  const AtlasBackground({
    super.key,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            context.atlas.background,
            context.atlas.backgroundSecondary,
            context.atlas.background,
          ],
        ),
      ),
      child: child,
    );
  }
}