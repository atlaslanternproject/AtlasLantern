import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
class Dice3DViewer extends StatelessWidget {
  const Dice3DViewer({
    super.key,
    required this.assetPath,
    this.size = 180,
    this.autoRotate = false,
    this.cameraControls = false,
  });
  final String assetPath;
  final double size;
  final bool autoRotate;
  final bool cameraControls;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ModelViewer(
        src: "assets/models/dice/d20.glb",
        alt: "Atlas Dice",
        backgroundColor: Colors.transparent,
        ar: false,
        autoRotate: autoRotate,
        cameraControls: cameraControls,
        cameraOrbit: "35deg 75deg 2.3m",
        cameraTarget: "0m 0m 0m",
        exposure: 1.4,
        shadowIntensity: 1.0,
        disableZoom: true,
      ),
    );
  }
}