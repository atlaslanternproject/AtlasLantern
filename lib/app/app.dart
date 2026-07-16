import 'package:flutter/material.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class AtlasLanternApp extends StatelessWidget {
  const AtlasLanternApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AtlasLantern',
      debugShowCheckedModeBanner: false,

      theme: AtlasLanternTheme.light,

      routerConfig: atlasRouter,
    );
  }
}