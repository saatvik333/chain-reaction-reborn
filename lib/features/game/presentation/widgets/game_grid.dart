import 'dart:async';
import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/domain/entities/flying_atom.dart';
import 'package:chain_reaction/features/game/presentation/providers/providers.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:chain_reaction/features/game/presentation/widgets/flying_atom_widget.dart';
import 'package:chain_reaction/features/game/presentation/widgets/scoped_cell_widget.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The game board: cells ruled by hairlines, plus the orbs flying between
/// them.
///
/// The board is a single keyboard focus stop. Arrow keys move the selection,
/// Enter or Space places an orb on the selected cell.
class GameGrid extends ConsumerStatefulWidget {
  const GameGrid({this.isPaused = false, super.key});

  /// Freezes the orb animations (the pause menu is open).
  final bool isPaused;

  @override
  ConsumerState<GameGrid> createState() => _GameGridState();
}

class _GameGridState extends ConsumerState<GameGrid>
    with SingleTickerProviderStateMixin {
  /// Drives every orb animation on the board, 0.0 to 1.0 on a loop.
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: AppDimensions.masterAnimationDurationSec),
  );
  final FocusNode _focusNode = FocusNode(debugLabel: 'game_grid');
  int _selectedRow = 0;
  int _selectedCol = 0;

  /// The selection ring is only for keyboard users.
  bool _showSelection =
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    _motion.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onHighlightModeChanged(FocusHighlightMode mode) {
    final show = mode == FocusHighlightMode.traditional;
    if (show != _showSelection) setState(() => _showSelection = show);
  }

  void _runMotion({required bool enabled}) {
    if (enabled) {
      if (!_motion.isAnimating) unawaited(_motion.repeat());
    } else if (_motion.isAnimating) {
      _motion.stop();
    }
  }

  void _select(int row, int col) {
    if (row == _selectedRow && col == _selectedCol) return;
    setState(() {
      _selectedRow = row;
      _selectedCol = col;
    });
  }

  void _handleCellTap(int row, int col) {
    _select(row, col);
    _focusNode.requestFocus();
    ref.read(gameProvider.notifier).placeAtom(col, row);
  }

  KeyEventResult _handleKeyEvent(KeyEvent event, int rows, int cols) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final row = _selectedRow.clamp(0, rows - 1);
    final col = _selectedCol.clamp(0, cols - 1);

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      _select(math.max(row - 1, 0), col);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _select(math.min(row + 1, rows - 1), col);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _select(row, math.max(col - 1, 0));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _select(row, math.min(col + 1, cols - 1));
    } else if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space)) {
      _handleCellTap(row, col);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final rows = ref.watch(gameProvider.select((game) => game?.rows ?? 0));
    final cols = ref.watch(gameProvider.select((game) => game?.cols ?? 0));
    final theme = ref.watch(themeProvider);
    final l10n = AppLocalizations.of(context)!;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isRotationOn = !reduceMotion && theme.isAtomRotationOn;
    final isVibrationOn = !reduceMotion && theme.isAtomVibrationOn;
    final isBreathingOn = !reduceMotion && theme.isAtomBreathingOn;
    _runMotion(
      enabled:
          !widget.isPaused && (isRotationOn || isVibrationOn || isBreathingOn),
    );

    if (rows == 0 || cols == 0) return const SizedBox.shrink();

    final selectedRow = _selectedRow.clamp(0, rows - 1);
    final selectedCol = _selectedCol.clamp(0, cols - 1);
    final showSelection = _showSelection && _focusNode.hasFocus;
    final p = context.palette;
    final outlineColor = orbOutlineColor(p);
    final flightDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: AppDimensions.flightDurationMs);

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onFocusChange: (_) => setState(() {}),
      onKeyEvent: (_, event) => _handleKeyEvent(event, rows, cols),
      child: Semantics(
        container: true,
        label: l10n.gameBoardLabel,
        hint: l10n.gameBoardHint,
        child: Center(
          child: AspectRatio(
            aspectRatio: cols / rows,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellSize = Size(
                  constraints.maxWidth / cols,
                  constraints.maxHeight / rows,
                );
                final atomSize = math.min(cellSize.width, cellSize.height);

                return Stack(
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: _GridLinesPainter(
                          rows: rows,
                          cols: cols,
                          color: p.line,
                        ),
                        child: Column(
                          children: [
                            for (var row = 0; row < rows; row++)
                              Expanded(
                                child: Row(
                                  children: [
                                    for (var col = 0; col < cols; col++)
                                      ScopedCellWidget(
                                        row: row,
                                        col: col,
                                        onTap: _handleCellTap,
                                        animation: _motion,
                                        angleOffset: _phaseOffset(row, col),
                                        atomSize: atomSize,
                                        washColor: p.fg,
                                        focusColor: p.accentStroke,
                                        outlineColor: outlineColor,
                                        isAtomRotationOn: isRotationOn,
                                        isAtomVibrationOn: isVibrationOn,
                                        isAtomBreathingOn: isBreathingOn,
                                        isCellHighlightOn:
                                            theme.isCellHighlightOn,
                                        isKeyboardSelected:
                                            showSelection &&
                                            row == selectedRow &&
                                            col == selectedCol,
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    _FlyingAtomsLayer(
                      cellSize: cellSize,
                      outlineColor: outlineColor,
                      duration: flightDuration,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Spreads animation phases over the board so cells don't move in lockstep.
  static double _phaseOffset(int row, int col) {
    const phasePrime1 = 13;
    const phasePrime2 = 23;
    const phaseMod = 100;
    return ((col * phasePrime1 + row * phasePrime2) % phaseMod) / phaseMod;
  }
}

/// The 1 dp lines between the cells and around the board.
class _GridLinesPainter extends CustomPainter {
  _GridLinesPainter({
    required this.rows,
    required this.cols,
    required this.color,
  });

  final int rows;
  final int cols;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = AppDimensions.hairline;
    // The outer lines sit just inside the board.
    const half = AppDimensions.hairline / 2;
    for (var col = 0; col <= cols; col++) {
      final x = (size.width * col / cols).clamp(half, size.width - half);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var row = 0; row <= rows; row++) {
      final y = (size.height * row / rows).clamp(half, size.height - half);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridLinesPainter old) =>
      old.rows != rows || old.cols != cols || old.color != color;
}

/// The orbs in flight; rebuilds without touching the cells.
class _FlyingAtomsLayer extends ConsumerWidget {
  const _FlyingAtomsLayer({
    required this.cellSize,
    required this.outlineColor,
    required this.duration,
  });

  final Size cellSize;
  final Color outlineColor;
  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final atoms = ref.watch(
      gameProvider.select((game) => game?.flyingAtoms ?? const <FlyingAtom>[]),
    );
    if (atoms.isEmpty) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            for (final atom in atoms)
              FlyingAtomWidget(
                key: ValueKey(atom.id),
                atom: atom,
                cellSize: cellSize,
                outlineColor: outlineColor,
                duration: duration,
              ),
          ],
        ),
      ),
    );
  }
}
