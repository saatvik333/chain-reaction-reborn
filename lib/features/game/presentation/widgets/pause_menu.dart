import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hairline/hairline.dart';

/// What the player chose on the [PauseMenu].
enum PauseMenuAction {
  /// Open Settings above the paused game.
  settings,

  /// Discard the current game and start over (already confirmed).
  newGame,

  /// Leave for Home; the game stays saved.
  exit,
}

/// Flat contextual pause sheet over the live board (`showHairlineSheet`).
/// Resume, Settings, New game (inline confirmation), and Exit.
class PauseMenu extends StatefulWidget {
  const PauseMenu({super.key});

  static Future<PauseMenuAction?> open(BuildContext context) =>
      showHairlineSheet<PauseMenuAction>(
        context: context,
        builder: (_) => const PauseMenu(),
      );

  @override
  State<PauseMenu> createState() => _PauseMenuState();
}

class _PauseMenuState extends State<PauseMenu> {
  final _resume = FocusNode(debugLabel: 'pause_resume');
  final _newGame = FocusNode(debugLabel: 'pause_new_game');
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _resume.requestFocus();
    });
  }

  @override
  void dispose() {
    _resume.dispose();
    _newGame.dispose();
    super.dispose();
  }

  void _close([PauseMenuAction? action]) => Navigator.of(context).pop(action);

  void _handleEscape() {
    if (_asking) {
      _setAsking(asking: false);
    } else {
      _close();
    }
  }

  void _setAsking({required bool asking}) {
    setState(() => _asking = asking);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        (_asking ? _newGame : _resume).requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget action({
      required String label,
      required VoidCallback onTap,
      bool filled = false,
      bool destructive = false,
      FocusNode? focusNode,
    }) {
      return HairlineActionPill(
        label: label,
        filled: filled,
        destructive: destructive,
        focusNode: focusNode,
        onTap: onTap,
      );
    }

    return PopScope(
      canPop: !_asking,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _asking) _setAsking(asking: false);
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _handleEscape,
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HairlineValue(l10n.paused, size: HairlineTokens.valueHud),
            const SizedBox(height: HairlineTokens.pad),
            HairlineSlot(
              state: _asking ? HairlineUiState.active : HairlineUiState.idle,
              child: _asking
                  ? Text(
                      l10n.newGameQuestion,
                      textAlign: TextAlign.center,
                      style: HairlineType.sub.copyWith(
                        fontSize: context.hairlineSp(HairlineTokens.sub),
                        color: context.hairline.accentText,
                      ),
                    )
                  : action(
                      label: l10n.resume,
                      filled: true,
                      focusNode: _resume,
                      onTap: _close,
                    ),
            ),
            if (!_asking) ...[
              const SizedBox(height: HairlineTokens.pad),
              action(
                label: l10n.settingsTitle,
                onTap: () => _close(PauseMenuAction.settings),
              ),
            ],
            const SizedBox(height: HairlineTokens.pad),
            action(
              label: _asking ? l10n.cancel : l10n.newGame,
              focusNode: _newGame,
              onTap: () => _setAsking(asking: !_asking),
            ),
            const SizedBox(height: HairlineTokens.pad),
            action(
              label: _asking ? l10n.startOver : l10n.exitGame,
              filled: _asking,
              destructive: !_asking,
              onTap: () => _close(
                _asking ? PauseMenuAction.newGame : PauseMenuAction.exit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
