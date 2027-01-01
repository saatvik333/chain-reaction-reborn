import 'dart:async';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shortcuts to the secondary pages: settings, shop and info, dim and evenly
/// spaced. Each is pushed on top of Home, so back always returns here.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key});

  /// The bar's height. Home reserves the same space above its content, which
  /// keeps the content on the screen's centre line.
  static const double height =
      AppDimensions.minTapTarget + AppDimensions.paddingM;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget destination(Glyph glyph, String label, String routeName) {
      return GlyphButton(
        glyph: glyph,
        label: label,
        onTap: () => unawaited(context.pushNamed(routeName)),
      );
    }

    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          destination(
            Glyph.settings,
            l10n.settingsTitle,
            AppRouteNames.settings,
          ),
          destination(Glyph.bag, l10n.shopTitle, AppRouteNames.shop),
          destination(Glyph.info, l10n.infoTitle, AppRouteNames.info),
        ],
      ),
    );
  }
}
