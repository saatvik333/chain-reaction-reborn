import 'dart:async';

import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// Shortcuts to Settings and Info. Shop is gone; every theme is free.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.hairline;

    return HairlineBottomBar.withSettings(
      onSettings: () => unawaited(context.pushNamed(AppRouteNames.settings)),
      rest: [
        HairlineBottomBarItem(
          label: l10n.infoTitle,
          icon: HairlineChevron(dir: 1, color: p.dim),
          onTap: () => unawaited(context.pushNamed(AppRouteNames.info)),
        ),
      ],
    );
  }
}
