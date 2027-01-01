import 'package:flutter/widgets.dart';

import 'components.dart';
import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'text.dart';
import 'tokens.dart';
import 'type.dart';

/// In-game readout. Caption, one large value, and a status line occupy
/// reserved slots so loading, empty and error do not move the instrument.
class HairlineHud extends StatelessWidget {
  const HairlineHud({
    required this.caption,
    required this.value,
    this.status,
    this.state = HairlineUiState.idle,
    this.valueSize = 64,
    super.key,
  });

  final String caption;
  final String value;
  final String? status;
  final HairlineUiState state;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.stableLayout);
    assert(HairlineRules.explicitStates);
    assert(HairlineRules.modeAgnostic);
    assert(HairlineRules.minimalLanguage);
    final paint = HairlineStatePaint.of(state);
    final p = context.hairline;
    final captionH =
        HairlineTokens.CAPTION * HairlineTokens.captionLineHeight;
    final valueH = valueSize * 1.15;
    final statusH =
        HairlineTokens.sub * HairlineTokens.subLineHeight;
    final shownValue = switch (state) {
      HairlineUiState.loading => '—',
      HairlineUiState.empty => '—',
      _ => value,
    };
    final shownStatus = status ??
        switch (state) {
          HairlineUiState.loading => 'Loading',
          HairlineUiState.empty => 'Nothing yet',
          HairlineUiState.error => 'Something went wrong',
          _ => '',
        };
    return HairlineState(
      state: state,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HairlineSlot(
            minHeight: captionH < HairlineTokens.captionFloor
                ? HairlineTokens.captionFloor
                : captionH,
            child: HairlineCaption(caption),
          ),
          HairlineSlot(
            minHeight: valueH,
            child: HairlineValue(
              shownValue,
              size: valueSize,
              color: paint.enabled ? p.fg : p.dim,
            ),
          ),
          HairlineSlot(
            minHeight: statusH,
            child: shownStatus.isEmpty
                ? const SizedBox.shrink()
                : HairlineFitText(
                    shownStatus,
                    style: HairlineType.sub.copyWith(
                      fontSize: context.hairlineSp(HairlineTokens.sub),
                      color: paint.secondLineIsAlert ? p.accentText : p.dim,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
