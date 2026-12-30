// CREAZIONE GUIDATA — disposizione di un passo (mockup telefono e computer): sul telefono le
// scelte e sotto il riquadro della voce scelta ([sideFirst]: prima il riquadro); sul computer il
// riquadro a destra, largo AtlasLayout.creationSideWidth. Le soglie vengono da atlas_layout.dart.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';

class CreationTwoPanes extends StatelessWidget {
  const CreationTwoPanes({super.key, required this.main, this.side, this.sideFirst = false});

  final Widget main;
  final Widget? side;
  final bool sideFirst;

  @override
  Widget build(BuildContext context) {
    final wide = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.computer;
    if (!wide) {
      const gap = SizedBox(height: AtlasSpacing.md);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (side != null && sideFirst) ...[side!, gap],
        main,
        if (side != null && !sideFirst) ...[gap, side!],
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: main),
      const SizedBox(width: AtlasSpacing.lg),
      SizedBox(width: AtlasLayout.creationSideWidth, child: side ?? const SizedBox()),
    ]);
  }
}
