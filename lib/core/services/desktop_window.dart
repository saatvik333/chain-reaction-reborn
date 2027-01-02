import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/legacy.dart';

/// Desktop window actions used by the menu bar and shortcuts.
///
/// Tests override [desktopWindowProvider] so widget tests do not call the
/// native window plugin.
abstract class DesktopWindow {
  Future<void> close();

  Future<bool> isFullScreen();

  Future<void> setFullScreen(bool value);
}

/// The real window, through `window_manager`.
class PluginDesktopWindow implements DesktopWindow {
  const PluginDesktopWindow();

  @override
  Future<void> close() => windowManager.close();

  @override
  Future<bool> isFullScreen() => windowManager.isFullScreen();

  @override
  Future<void> setFullScreen(bool value) => windowManager.setFullScreen(value);
}

final desktopWindowProvider = Provider<DesktopWindow>(
  (ref) => const PluginDesktopWindow(),
);
