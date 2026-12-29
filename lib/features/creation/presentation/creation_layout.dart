// CREAZIONE GUIDATA — disposizione di un passo (mockup telefono e computer): sul telefono le
// scelte e sotto il riquadro della voce scelta; sul computer il riquadro a destra, largo
// AtlasLayout.creationSideWidth. Le soglie vengono da atlas_layout.dart (mai misure a mano).
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';

class CreationTwoPanes extends StatelessWidget {
  const CreationTwoPanes({super.key, required this.main, this.side});

  final Widget main;
  final Widget? side;

  @override
  Widget build(BuildContext context) {
    final wide = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.computer;
    if (!wide) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        main,
        if (side != null) ...[const SizedBox(height: AtlasSpacing.md), side!],
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: main),
      const SizedBox(width: AtlasSpacing.lg),
      SizedBox(width: AtlasLayout.creationSideWidth, child: side ?? const SizedBox()),
    ]);
  }
}
