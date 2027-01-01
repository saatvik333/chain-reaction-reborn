import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:flutter/material.dart';

/// Picks one of [options] with previous/next chevrons: a spaced caption, then
/// the value in Light between the chevrons.
///
/// The value's slot is sized for the tallest option (every option is laid out
/// invisibly), so stepping through options never moves anything, and large
/// text wraps rather than shrinking. Selectors stop at their ends: the
/// chevron towards a missing option is disabled.
///
/// The selector is one adjustable node (value, increase, decrease); the
/// chevrons are also buttons named [previousTooltip] and [nextTooltip].
class GameSelector extends StatelessWidget {
  const GameSelector({
    required this.label,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    required this.previousTooltip,
    required this.nextTooltip,
    super.key,
  }) : assert(
         selectedIndex >= 0 && selectedIndex < options.length,
         'selectedIndex must point into options',
       );

  final String label;

  /// Display names of the choices, in order.
  final List<String> options;
  final int selectedIndex;

  /// Called with the index of the newly chosen option.
  final ValueChanged<int> onChanged;
  final String previousTooltip;
  final String nextTooltip;

  /// Size of the value text.
  static const double valueSize = 28;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasPrevious = selectedIndex > 0;
    final hasNext = selectedIndex < options.length - 1;
    final previous = hasPrevious ? () => onChanged(selectedIndex - 1) : null;
    final next = hasNext ? () => onChanged(selectedIndex + 1) : null;
    final valueStyle = AppType.value(valueSize).copyWith(color: p.fg);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      value: options[selectedIndex],
      increasedValue: hasNext ? options[selectedIndex + 1] : null,
      decreasedValue: hasPrevious ? options[selectedIndex - 1] : null,
      onIncrease: next,
      onDecrease: previous,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              AppType.caps(label),
              style: AppType.caption.copyWith(color: p.dim),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingS),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTapTarget,
            ),
            child: Row(
              children: [
                GlyphButton(
                  glyph: Glyph.previous,
                  label: previousTooltip,
                  onTap: previous,
                  color: p.fg,
                ),
                Expanded(
                  // Every option is laid out, all but the chosen one
                  // invisibly, so the slot is as tall as the tallest option
                  // at this width and text scale: stepping never moves
                  // anything, and large text wraps instead of shrinking.
                  child: ExcludeSemantics(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final (i, option) in options.indexed)
                          Visibility(
                            visible: i == selectedIndex,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: Text(
                              option,
                              textAlign: TextAlign.center,
                              style: valueStyle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                GlyphButton(
                  glyph: Glyph.next,
                  label: nextTooltip,
                  onTap: next,
                  color: p.fg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
