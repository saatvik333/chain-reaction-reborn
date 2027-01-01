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

  /// Shared width so New game / Keep playing and Exit / Start over keep
  /// the same rects when the question appears.
  double _actionWidth(BuildContext context, AppLocalizations l10n) {
    final style = HairlineType.control.copyWith(
      fontSize: context.hairlineSp(HairlineTokens.control),
    );
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final label in [
      l10n.resume,
      l10n.newGame,
      l10n.keepPlaying,
      l10n.exitGame,
      l10n.startOver,
    ]) {
      final w =
          hairlineMeasure(label, style, scaler) +
          HairlineTokens.pillHorizontalPad * 2;
      if (w > widest) widest = w;
    }
    if (widest < HairlineTokens.pillMinWidth) {
      widest = HairlineTokens.pillMinWidth;
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actionWidth = _actionWidth(context, l10n);

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      child: HairlineSurface(
        scrolls: true,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            child: HairlineColumn(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HairlineHud(
                    caption: l10n.paused,
                    value: '—',
                    status: '',
                    state: _asking
                        ? HairlineUiState.active
                        : HairlineUiState.idle,
                    valueSize: HairlineTokens.valuePage,
                  ),
                  const SizedBox(height: HairlineTokens.pad),
                  HairlineSlot(
                    state: _asking
                        ? HairlineUiState.active
                        : HairlineUiState.idle,
                    child: Center(
                      child: _asking
                          ? Text(
                              l10n.newGameQuestion,
                              textAlign: TextAlign.center,
                              style: HairlineType.label.copyWith(
                                color: context.hairline.accentText,
                              ),
                            )
                          : Focus(
                              focusNode: _resume,
                              child: HairlinePill(
                                label: l10n.resume,
                                filled: true,
                                maxWidth: actionWidth,
                                onTap: _close,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: HairlineTokens.pad),
                  Align(
                    child: Focus(
                      focusNode: _newGame,
                      child: HairlinePill(
                        label: _asking ? l10n.keepPlaying : l10n.newGame,
                        maxWidth: actionWidth,
                        onTap: () => _setAsking(asking: !_asking),
                      ),
                    ),
                  ),
                  const SizedBox(height: HairlineTokens.pad),
                  Align(
                    child: HairlinePill(
                      label: _asking ? l10n.startOver : l10n.exitGame,
                      filled: _asking,
                      maxWidth: actionWidth,
                      onTap: () => _close(
                        _asking
                            ? PauseMenuAction.newGame
                            : PauseMenuAction.exit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
