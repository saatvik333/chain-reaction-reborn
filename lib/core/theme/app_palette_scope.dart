import 'dart:async';

import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairline/hairline.dart';

/// Provides the current Hairline palette (cross-fading on change) and the
/// haptic tick for interface controls, honouring the haptics setting.
///
/// `MainApp` wraps its navigator in it; widget tests wrap their app the same
/// way.
class AppPaletteScope extends ConsumerWidget {
  const AppPaletteScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:palette, :hapticOn) = ref.watch(
      themeProvider.select((s) => (palette: s.palette, hapticOn: s.isHapticOn)),
    );
    return HairlineAnimatedScope(
      palette: palette,
      onHaptic: hapticOn ? _tick : null,
      child: child,
    );
  }

  static void _tick() {
    unawaited(HapticFeedback.selectionClick());
  }
}
