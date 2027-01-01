import 'dart:async';

import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the current theme's palette (cross-fading on change) and the
/// haptic tick for interface controls, honouring the haptics setting.
///
/// `MainApp` wraps its navigator in it; widget tests wrap their app in it the
/// same way (`MaterialApp(builder: (_, child) => AppPaletteScope(child: child!))`).
class AppPaletteScope extends ConsumerWidget {
  const AppPaletteScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:palette, :hapticOn) = ref.watch(
      themeProvider.select((s) => (palette: s.palette, hapticOn: s.isHapticOn)),
    );
    return AnimatedPaletteScope(
      palette: palette,
      onFeedback: hapticOn ? _tick : null,
      child: child,
    );
  }

  /// The platform's own feedback, which also honours the system
  /// touch-feedback setting.
  static void _tick(UiFeedback kind) {
    unawaited(switch (kind) {
      UiFeedback.tap => HapticFeedback.selectionClick(),
      UiFeedback.toggle => HapticFeedback.lightImpact(),
    });
  }
}
