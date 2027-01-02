import 'package:chain_reaction/core/services/desktop_window.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';

/// Configures and shows the desktop window using `window_manager`.
Future<void> showDesktopWindow() async {
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(1024, 768),
    minimumSize: Size(800, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    title: 'Chain Reaction Reborn',
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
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
