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
        src: assetPath,
        alt: "Atlas Dice",
        backgroundColor: Colors.transparent,
        ar: false,
        autoRotate: false,
        cameraControls: true,
        cameraOrbit: "45deg 60deg auto",
        cameraTarget: "0m 0m 0m",
        fieldOfView: "30deg",
        exposure: 1.4,
        shadowIntensity: 1.0,
        disableZoom: true,
      ),
    );
  }
}