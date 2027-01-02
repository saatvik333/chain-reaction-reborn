import 'dart:async';

import 'package:chain_reaction/core/services/desktop_window.dart';
import 'package:chain_reaction/core/services/platform_support.dart';
import 'package:chain_reaction/core/utils/app_version.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuitIntent extends Intent {
  const QuitIntent();
}

class GoBackIntent extends Intent {
  const GoBackIntent();
}

class ToggleFullscreenIntent extends Intent {
  const ToggleFullscreenIntent();
}

/// A wrapper that adds Desktop-specific integrations:
/// - Keyboard shortcuts: Esc goes back everywhere; F11 (fullscreen) and
///   Ctrl+Q (quit) exist only on desktop, where the window plugin does.
/// - Native menu bar (macOS)
/// - Mouse back button (desktop; browsers handle their own history)
class DesktopIntegrationWrapper extends ConsumerWidget {
  const DesktopIntegrationWrapper({
    required this.child,
    required this.navigatorKey,
    super.key,
  });
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: l10n.appName,
          menus: [
            PlatformMenuItem(
              label: l10n.aboutLabel,
              onSelected: () => unawaited(_showAbout(ref, l10n)),
            ),
            if (PlatformProvidedMenuItem.hasMenu(
              PlatformProvidedMenuItemType.quit,
            ))
              const PlatformProvidedMenuItem(
                type: PlatformProvidedMenuItemType.quit,
              ),
          ],
        ),
        PlatformMenu(
          label: l10n.viewLabel,
          menus: [
            PlatformMenuItem(
              label: l10n.toggleFullscreen,
              shortcut: const SingleActivator(LogicalKeyboardKey.f11),
              onSelected: () => unawaited(_toggleFullscreen(ref)),
            ),
          ],
        ),
      ],
      child: Shortcuts(
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.escape):
              const GoBackIntent(),
          if (isDesktopPlatform) ...{
            const SingleActivator(LogicalKeyboardKey.keyQ, control: true):
                const QuitIntent(),
            const SingleActivator(LogicalKeyboardKey.f11):
                const ToggleFullscreenIntent(),
          },
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            GoBackIntent: CallbackAction<GoBackIntent>(
              onInvoke: (intent) {
                _goBack();
                return null;
              },
            ),
            QuitIntent: CallbackAction<QuitIntent>(
              onInvoke: (intent) {
                unawaited(ref.read(desktopWindowProvider).close());
                return null;
              },
            ),
            ToggleFullscreenIntent: CallbackAction<ToggleFullscreenIntent>(
              onInvoke: (intent) {
                unawaited(_toggleFullscreen(ref));
                return null;
              },
            ),
          },
          child: Listener(
            onPointerDown: (event) {
              // Browsers turn the back button into history navigation, which
              // the router already follows; handling it here would pop twice.
              if (isDesktopPlatform &&
                  event.kind == PointerDeviceKind.mouse &&
                  (event.buttons & kBackMouseButton) != 0) {
                _goBack();
              }
            },
            child: child,
          ),
        ),
      ),
    );
  }

  /// Pops one route. At the root there is nothing to go back to, so a desktop
  /// window is never minimized by Esc or the mouse back button.
  void _goBack() {
    final navigator = navigatorKey.currentState;
    if (navigator != null && navigator.canPop()) {
      unawaited(navigator.maybePop());
    }
  }

  Future<void> _showAbout(WidgetRef ref, AppLocalizations l10n) async {
    String? version;
    try {
      version = await ref.read(appVersionProvider.future);
    } on Object {
      // Show the dialog without a version rather than not at all.
    }
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    showAboutDialog(
      context: context,
      applicationName: l10n.appName,
      applicationVersion: version,
      applicationLegalese: l10n.appLegalese,
    );
  }

  Future<void> _toggleFullscreen(WidgetRef ref) async {
    if (!isDesktopPlatform) return;
    final window = ref.read(desktopWindowProvider);
    final isFullScreen = await window.isFullScreen();
    await window.setFullScreen(!isFullScreen);
  }
}
