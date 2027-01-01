import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hairline/hairline.dart';

/// What the player chose on the [PauseMenu].
enum PauseMenuAction {
  /// Discard the current game and start over (already confirmed).
  newGame,

  /// Leave for Home; the game stays saved.
  exit,
}

/// Cross-fades a canvas page; no dialog chrome.
class HairlinePageRoute<T> extends PageRoute<T> {
  HairlinePageRoute({required this.builder, required this.duration});

  final WidgetBuilder builder;
  final Duration duration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(opacity: animation, child: child);
  }
}

/// The pause menu: a Hairline page over the game. Resume, New game and Exit.
/// New game asks in place so the layout does not jump.
class PauseMenu extends StatefulWidget {
  const PauseMenu({super.key});

  static Future<PauseMenuAction?> open(BuildContext context) =>
      Navigator.of(context).push(
        HairlinePageRoute<PauseMenuAction>(
          builder: (_) => const PauseMenu(),
          duration: context.hairlineMotion(HairlineMotion.overlay),
        ),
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

  void _setAsking({required bool asking}) {
    setState(() => _asking = asking);
    _newGame.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget action({
      required String label,
      required VoidCallback onTap,
      bool filled = false,
      FocusNode? focusNode,
    }) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final pill = HairlinePill(
            label: label,
            filled: filled,
            maxWidth: constraints.maxWidth,
            onTap: onTap,
          );
          if (focusNode == null) return pill;
          return Focus(focusNode: focusNode, child: pill);
        },
      );
    }

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      child: HairlineSurface(
        scrolls: true,
        child: HairlineCenteredScroll(
          child: HairlineColumn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HairlineValue(
                  l10n.paused,
                  size: HairlineTokens.valuePage,
                ),
                const SizedBox(
                  height: HairlineTokens.pad + HairlineTokens.gap,
                ),
                HairlineSlot(
                  state: _asking
                      ? HairlineUiState.active
                      : HairlineUiState.idle,
                  child: _asking
                      ? Text(
                          l10n.newGameQuestion,
                          textAlign: TextAlign.center,
                          style: HairlineType.sub.copyWith(
                            fontSize: context.hairlineSp(
                              HairlineTokens.sub,
                            ),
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
                const SizedBox(height: HairlineTokens.pad),
                action(
                  label: _asking ? l10n.keepPlaying : l10n.newGame,
                  focusNode: _newGame,
                  onTap: () => _setAsking(asking: !_asking),
                ),
                const SizedBox(height: HairlineTokens.pad),
                action(
                  label: _asking ? l10n.startOver : l10n.exitGame,
                  filled: _asking,
                  onTap: () => _close(
                    _asking ? PauseMenuAction.newGame : PauseMenuAction.exit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
