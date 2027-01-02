import 'package:chain_reaction/core/services/desktop_window.dart';

/// Web stub: desktop window management is not used in browsers.
Future<void> showDesktopWindow() async {}

/// No-op [DesktopWindow] for platforms without `dart:io` (Web).
class PluginDesktopWindow implements DesktopWindow {
  const PluginDesktopWindow();

  @override
  Future<void> close() async {}

  @override
  Future<bool> isFullScreen() async => false;

  @override
  Future<void> setFullScreen(bool value) async {}
}
