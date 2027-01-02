import 'package:chain_reaction/core/services/desktop_window_stub.dart'
    if (dart.library.io) 'package:chain_reaction/core/services/desktop_window_io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:chain_reaction/core/services/desktop_window_stub.dart'
    if (dart.library.io) 'package:chain_reaction/core/services/desktop_window_io.dart';

/// Desktop window actions used by the menu bar and shortcuts.
///
/// Tests override [desktopWindowProvider] so widget tests do not call the
/// native window plugin.
abstract class DesktopWindow {
  Future<void> close();

  Future<bool> isFullScreen();

  Future<void> setFullScreen(bool value);
}

final desktopWindowProvider = Provider<DesktopWindow>(
  (ref) => const PluginDesktopWindow(),
);
