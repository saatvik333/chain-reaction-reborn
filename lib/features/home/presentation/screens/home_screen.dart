import 'dart:math' as math;

import 'package:chain_reaction/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_controls.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:hairline/hairline.dart';

/// The lobby: the game mark and title, then match setup and Play.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HairlineInstrumentPage(
      instrument: _HomeLobby(),
      bottomBar: HomeBottomBar(),
    );
  }
}

class _HomeLobby extends StatelessWidget {
  const _HomeLobby();

  static const double _fillMinHeight = 680;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fill = constraints.maxHeight >= _fillMinHeight;
        final identity = _HomeIdentity(
          maxWidth: constraints.maxWidth,
          maxHeight: fill ? math.max(140, constraints.maxHeight * 0.38) : 148,
        );
        const setup = HairlineColumn(child: HomeControls());
        if (!fill) {
          return HairlineCenteredScroll(
            child: HairlineColumn(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  identity,
                  const SizedBox(height: HairlineTokens.pad),
                  const HomeControls(),
                  const SizedBox(height: HairlineTokens.pad),
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: identity,
              ),
            ),
            const SizedBox(height: HairlineTokens.pad),
            setup,
            const SizedBox(height: HairlineTokens.pad),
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
    final l10n = AppLocalizations.of(context)!;
    final side = math.min(maxWidth, maxHeight);
    final size = (side * 0.7).clamp(96.0, math.min(188.0, side)).toDouble();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: size,
          child: HomeOrb(maxSize: size),
        ),
        const SizedBox(height: HairlineTokens.pad),
        HairlineValue(
          l10n.appName,
          size: HairlineTokens.valueHud,
        ),
      ],
    );
  }
}
