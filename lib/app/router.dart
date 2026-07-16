import 'package:go_router/go_router.dart';

import '../features/auth/presentation/pages/login_page.dart';

final atlasRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const LoginPage();
      },
    ),
  ],
);