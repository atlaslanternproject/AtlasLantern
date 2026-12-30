// CREAZIONE GUIDATA — disposizione di un passo (mockup telefono e computer): sul telefono le
// scelte e sotto il riquadro della voce scelta ([sideFirst]: prima il riquadro); sul computer il
// riquadro a destra, largo AtlasLayout.creationSideWidth. Le soglie vengono da atlas_layout.dart.
// [follow]: sul computer il riquadro resta in vista mentre si scorre (creation_follow.dart).
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';
import 'creation_follow.dart';

class CreationTwoPanes extends StatefulWidget {
  const CreationTwoPanes({super.key, required this.main, this.side, this.sideFirst = false, this.follow = false});

  final Widget main;
  final Widget? side;
  final bool sideFirst;
  final bool follow;

  @override
  State<CreationTwoPanes> createState() => _CreationTwoPanesState();
}

class _CreationTwoPanesState extends State<CreationTwoPanes> {
  final _area = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final CreationTwoPanes(:main, :side, :sideFirst, :follow) = widget;
    final wide = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.computer;
    if (!wide) {
      final gap = SizedBox(height: AtlasLayout.isPhone(context) ? AtlasSpacing.sm2 : AtlasSpacing.md);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (side != null && sideFirst) ...[side, gap],
        main,
        if (side != null && !sideFirst) ...[gap, side],
      ]);
    }
    return Row(key: _area, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: main),
      const SizedBox(width: AtlasSpacing.lg),
      SizedBox(width: AtlasLayout.creationSideWidth, child: side == null ? null : (follow ? CreationFollow(area: _area, child: side) : side)),
    ]);
  }
}
