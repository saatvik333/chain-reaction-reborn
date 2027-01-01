import 'package:chain_reaction/features/game/presentation/screens/game_screen.dart';
import 'package:chain_reaction/features/game/presentation/screens/winner_screen.dart';
import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/features/home/presentation/screens/info_screen.dart';
import 'package:chain_reaction/features/settings/presentation/screens/settings_screen.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// Provider for the GoRouter instance.
///
/// Every page except Home is a child of Home, so any navigation (`go`, `push`
/// or a deep link) leaves a `[home, page]` stack and back always has a
/// destination. Game and winner pages need an `extra` that is lost on refresh
/// or deep links; without it they redirect to Home.
final goRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRouteNames.home,
        pageBuilder: (context, state) =>
            _page(context, state, const HomeScreen()),
        routes: [
          GoRoute(
            path: AppRoutes.game,
            name: AppRouteNames.game,
            redirect: (context, state) =>
                state.extra is GameRouteArgs ? null : AppRoutes.home,
            pageBuilder: (context, state) => _page(
              context,
              state,
              GameScreen(args: state.extra! as GameRouteArgs),
            ),
          ),
          GoRoute(
            path: AppRoutes.winner,
            name: AppRouteNames.winner,
            redirect: (context, state) =>
                state.extra is WinnerRouteArgs ? null : AppRoutes.home,
            pageBuilder: (context, state) => _page(
              context,
              state,
              WinnerScreen(args: state.extra! as WinnerRouteArgs),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            name: AppRouteNames.settings,
            pageBuilder: (context, state) =>
                _page(context, state, const SettingsScreen()),
          ),
          GoRoute(
            path: AppRoutes.info,
            name: AppRouteNames.info,
            pageBuilder: (context, state) =>
                _page(context, state, const InfoScreen()),
          ),
        ],
      ),
    ],
    errorPageBuilder: (context, state) =>
        _page(context, state, const RouteErrorScreen()),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// A cross-fade between pages; no transition at all when the OS asks to
/// reduce motion.
CustomTransitionPage<void> _page(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final duration = context.hairlineMotion(HairlineMotion.page);

  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (duration == Duration.zero) return child;
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeOut).animate(animation),
        child: child,
      );
    },
  );
}

/// Shown when the location matches no route: what happened, and the way back
/// to Home, in one centred column.
class RouteErrorScreen extends StatelessWidget {
  const RouteErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return HairlineSurface(
      child: Center(
        child: SingleChildScrollView(
          child: HairlineColumn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HairlineRowText(
                  label: l10n.routeErrorTitle,
                  sub: l10n.routeErrorMessage,
                ),
                const SizedBox(height: HairlineTokens.pad),
                HairlinePill(
                  label: l10n.mainMenu,
                  filled: true,
                  onTap: () => context.goNamed(AppRouteNames.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
