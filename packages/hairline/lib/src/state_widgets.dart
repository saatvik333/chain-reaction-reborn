import 'package:flutter/widgets.dart';

import 'components.dart';
import 'rules.dart';
import 'text.dart';
import 'tokens.dart';

/// A reserved slot: the child is laid out in a box that does not shrink
/// when [state] is loading, empty or error. Copy for those states is the
/// row's second line, never a spinner that changes the row height.
class HairlineSlot extends StatelessWidget {
  const HairlineSlot({
    required this.child,
    this.state = HairlineUiState.idle,
    this.minHeight = HairlineTokens.touch,
    this.minWidth,
    super.key,
  });

  final Widget child;
  final HairlineUiState state;
  final double minHeight;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.stableLayout);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minHeight,
        minWidth: minWidth ?? 0,
      ),
      child: child,
    );
  }
}

/// Status painted on the row it concerns: loading, empty or error.
/// The slot is at least 48 dp so the row does not jump when the phase
/// becomes ready.
class HairlineStatus extends StatelessWidget {
  const HairlineStatus({
    required this.label,
    required this.state,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String label;
  final HairlineUiState state;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.explicitStates);
    final paint = HairlineStatePaint.of(state);
    return HairlineSlot(
      state: state,
      minHeight: HairlineTokens.touch,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad / 2),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final text = HairlineRowText(
              label: label,
              sub: message,
              subAccent: paint.secondLineIsAlert,
            );
            if (actionLabel == null) return text;
            final pill = HairlinePill(
              label: actionLabel!,
              onTap: paint.enabled ? onAction : null,
            );
            // Stack the action under the label when the row cannot hold both.
            final stacked = constraints.maxWidth <
                HairlineTokens.pillMinWidth + HairlineTokens.columnMargin * 4;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  text,
                  const SizedBox(height: HairlineTokens.labelControlGap),
                  Align(alignment: Alignment.centerRight, child: pill),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: text),
                Flexible(child: pill),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Paints [child] for [state]: disabled uses reduced emphasis; selected
/// is left to the control (accent fill or radio).
class HairlineState extends StatelessWidget {
  const HairlineState({
    required this.state,
    required this.child,
    super.key,
  });

  final HairlineUiState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final paint = HairlineStatePaint.of(state);
    return IgnorePointer(
      ignoring: !paint.enabled,
      child: child,
    );
  }
}
