import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/providers/providers.dart';
import 'package:chain_reaction/features/game/presentation/widgets/cell_widget.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A [CellWidget] that watches only the cell at [row], [col], so a move
/// rebuilds just the cells it changes.
class ScopedCellWidget extends ConsumerWidget {
  const ScopedCellWidget({
    required this.row,
    required this.col,
    required this.onTap,
    required this.animation,
    required this.angleOffset,
    required this.atomSize,
    required this.washColor,
    required this.focusColor,
    required this.outlineColor,
    required this.isAtomRotationOn,
    required this.isAtomVibrationOn,
    required this.isAtomBreathingOn,
    required this.isCellHighlightOn,
    this.isKeyboardSelected = false,
    super.key,
  });

  final int row;
  final int col;
  final void Function(int row, int col) onTap;
  final Animation<double> animation;
  final double angleOffset;
  final double atomSize;
  final Color washColor;
  final Color focusColor;
  final Color outlineColor;
  final bool isAtomRotationOn;
  final bool isAtomVibrationOn;
  final bool isAtomBreathingOn;
  final bool isCellHighlightOn;
  final bool isKeyboardSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cell = ref.watch(gameProvider.select((game) => game?.grid[row][col]));
    if (cell == null) return const SizedBox.shrink();

    final rules = ref.watch(gameRulesProvider);
    final isEnabled = ref.watch(
      gameProvider.select((game) => canHumanPlace(rules, game, col, row)),
    );
    final ownerInfo = ref.watch(
      gameProvider.select((game) {
        final ownerId = cell.ownerId;
        if (game == null || ownerId == null) return null;
        final idx = game.players.indexWhere((p) => p.id == ownerId);
        if (idx < 0) return null;
        return (
          player: game.players[idx],
          seat: idx + 1,
          showSeat: game.players.length >= 3,
        );
      }),
    );
    final ownerColor = ownerInfo == null
        ? Colors.transparent
        : ref.watch(
            themeProvider.select((t) => t.getPlayerColor(ownerInfo.seat)),
          );
    final showSeatLabel =
        ownerInfo != null &&
        (ownerInfo.showSeat || MediaQuery.highContrastOf(context));
    final l10n = AppLocalizations.of(context)!;

    return CellWidget(
      cell: cell,
      cellColor: ownerColor,
      washColor: washColor,
      focusColor: focusColor,
      outlineColor: outlineColor,
      atomSize: atomSize,
      onTap: () => onTap(row, col),
      animation: animation,
      angleOffset: angleOffset,
      semanticLabel: ownerInfo == null
          ? l10n.cellEmpty(row + 1, col + 1)
          : l10n.cellOwned(
              row + 1,
              col + 1,
              ownerInfo.player.name,
              cell.atomCount,
            ),
      isEnabled: isEnabled,
      isAtomRotationOn: isAtomRotationOn,
      isAtomVibrationOn: isAtomVibrationOn,
      isAtomBreathingOn: isAtomBreathingOn,
      isCellHighlightOn: isCellHighlightOn,
      isKeyboardSelected: isKeyboardSelected,
      seatLabel: showSeatLabel ? ownerInfo.seat : null,
    );
  }
}
