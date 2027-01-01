import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What the player chose on the [PauseMenu].
enum PauseMenuAction {
  /// Discard the current game and start over (already confirmed).
  newGame,

  /// Leave for Home; the game stays saved.
  exit,
}

/// The pause menu: a page over the game on the canvas colour. Pops with the
/// chosen [PauseMenuAction]; Resume, back and Escape pop null, which means
/// resume.
///
/// New game asks in place: the question takes Resume's place, Keep playing
/// takes New game's (and its keyboard focus) and Start over takes Exit
/// game's, so nothing moves.
class PauseMenu extends StatefulWidget {
  const PauseMenu({super.key});

  /// Opens the menu over the current page.
  static Future<PauseMenuAction?> open(BuildContext context) =>
      Navigator.of(context).push(
        CanvasPageRoute<PauseMenuAction>(builder: (_) => const PauseMenu()),
      );

  @override
  State<PauseMenu> createState() => _PauseMenuState();
}

class _PauseMenuState extends State<PauseMenu> {
  final _resume = FocusNode(debugLabel: 'pause_resume');

  /// New game, and Keep playing in its place while asking.
  final _newGame = FocusNode(debugLabel: 'pause_new_game');
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    // Opening a page puts focus on its first target.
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
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppDimensions.paddingM);

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      child: Material(
        color: p.bg,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.column,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.paused,
                        textAlign: TextAlign.center,
                        style: AppType.value(
                          AppDimensions.fontGiant,
                        ).copyWith(color: p.fg),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingXL),
                    if (_asking)
                      ConstrainedBox(
                        // As tall as the Resume pill it replaces.
                        constraints: const BoxConstraints(
                          minHeight: AppDimensions.pillButtonHeight,
                        ),
                        child: Center(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              l10n.newGameQuestion,
                              textAlign: TextAlign.center,
                              style: AppType.label.copyWith(
                                color: p.accentText,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      PillButton(
                        text: l10n.resume,
                        type: PillButtonType.primary,
                        focusNode: _resume,
                        onTap: _close,
                      ),
                    gap,
                    PillButton(
                      text: _asking ? l10n.keepPlaying : l10n.newGame,
                      focusNode: _newGame,
                      onTap: () => _setAsking(asking: !_asking),
                    ),
                    gap,
                    if (_asking)
                      PillButton(
                        text: l10n.startOver,
                        type: PillButtonType.primary,
                        onTap: () => _close(PauseMenuAction.newGame),
                      )
                    else
                      PillButton(
                        text: l10n.exitGame,
                        onTap: () => _close(PauseMenuAction.exit),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
