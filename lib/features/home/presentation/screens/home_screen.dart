import 'dart:async';
import 'dart:math' as math;

import 'package:chain_reaction/features/home/presentation/widgets/home_controls.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// Canvas-first lobby: minimal top utility bar (`Info` | title | `Settings`),
/// centred game mark, and match setup with Play docked in the thumb zone.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HairlineInstrumentPage(
      topBar: HairlineTopBar(
        leading: HairlineTopBarButton(
          icon: const HairlineInfoIcon(),
          label: l10n.infoTitle,
          onTap: () => unawaited(context.pushNamed(AppRouteNames.info)),
        ),
        title: l10n.appName,
        trailing: HairlineTopBarButton(
          icon: const HairlineSettingsIcon(),
          label: l10n.settingsTitle,
          onTap: () => unawaited(context.pushNamed(AppRouteNames.settings)),
        ),
      ),
      instrument: const _HomeLobby(),
    );
  }
}

class _HomeLobby extends StatelessWidget {
  const _HomeLobby();

  static const double _fillMinHeight = 620;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fill = constraints.maxHeight >= _fillMinHeight;
        final identity = _HomeIdentity(
          maxWidth: constraints.maxWidth,
          maxHeight: fill ? math.max(140, constraints.maxHeight * 0.40) : 148,
        );
        const setup = HairlineColumn(child: HomeControls());
        if (!fill) {
          return HairlineCenteredScroll(
            child: HairlineColumn(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  identity,
                  const SizedBox(
                    height: HairlineTokens.pad + HairlineTokens.gap,
                  ),
                  const HomeControls(),
                  const SizedBox(height: HairlineTokens.dockGap),
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            Expanded(child: Center(child: identity)),
            const SizedBox(height: HairlineTokens.pad + HairlineTokens.gap),
            setup,
            const SizedBox(height: HairlineTokens.dockGap),
          ],
        );
      },
    );
  }
}

class _HomeIdentity extends StatelessWidget {
  const _HomeIdentity({required this.maxWidth, required this.maxHeight});

  final double maxWidth;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final side = math.min(maxWidth, maxHeight);
    final size = (side * 0.7).clamp(96.0, math.min(188.0, side)).toDouble();
    return SizedBox.square(
      dimension: size,
      child: HomeOrb(maxSize: size),
    );
  }
}
