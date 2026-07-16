import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


final router = GoRouter(
  initialLocation: '/',

  routes: [

    GoRoute(
      path: '/',
      builder: (context, state) {
        return const Scaffold(
          body: Center(
            child: Text(
              'AtlasLantern',
              style: TextStyle(fontSize: 32),
            ),
          ),
        );
      },
    ),

  ],
);