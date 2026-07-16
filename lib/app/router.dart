import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter atlasRouter = GoRouter(
  initialLocation: '/',

  routes: [

    GoRoute(
      path: '/',
      builder: (context, state) {
        return const AtlasHomePlaceholder();
      },
    ),

  ],
);


class AtlasHomePlaceholder extends StatelessWidget {
  const AtlasHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'AtlasLantern',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}