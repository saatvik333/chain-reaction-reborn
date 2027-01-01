import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A router with the real route names, nested under Home like the app's, whose
/// pages are placeholders showing `<name> page`.
///
/// Extras pushed to the game route are recorded in [gameExtras].
GoRouter buildHomeRouter({List<Object?>? gameExtras}) {
  GoRoute page(String path, String name) => GoRoute(
    path: path,
    name: name,
    builder: (_, state) {
      if (name == AppRouteNames.game) gameExtras?.add(state.extra);
      return Scaffold(body: Text('$name page'));
    },
  );

  return GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRouteNames.home,
        builder: (_, _) => const HomeScreen(),
        routes: [
          page(AppRoutes.game, AppRouteNames.game),
          page(AppRoutes.settings, AppRouteNames.settings),
          page(AppRoutes.shop, AppRouteNames.shop),
          page(AppRoutes.info, AppRouteNames.info),
        ],
      ),
    ],
  );
}
