import 'package:flutter/material.dart';
import 'router.dart';

class AtlasLanternApp extends StatelessWidget {
  const AtlasLanternApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: atlasRouter,
    );
  }
}