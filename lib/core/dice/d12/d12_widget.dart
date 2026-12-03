// Disegno del d12 (valore, misura, rotazione, selezionato): lo sceglie dice_visual.dart.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter/material.dart';
import '../3d/dice_3d_viewer.dart';
class D12Widget extends StatelessWidget {
  const D12Widget({
    super.key,
    required this.value,
    this.size = 180,
    this.rotation = 0,
    this.selected = false,
  });
  final int value;
  final double size;
  final double rotation;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    return Dice3DViewer(
      assetPath: "assets/models/dice/d12.glb",
      size: size,
      autoRotate: false,
      cameraControls: true,
    );
  }
}