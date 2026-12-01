// Widget principale: tema e router (che contiene il controllo di accesso).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class AtlasLanternApp extends ConsumerWidget {
  const AtlasLanternApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'AtlasLantern',
      theme: appTheme,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
