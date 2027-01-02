import 'package:flutter/widgets.dart';

import 'glyphs.dart';
import 'hits.dart';
import 'pressable.dart';
import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'tokens.dart';

/// One destination on [HairlineBottomBar]. Icons are line drawings; [on]
/// sits the glyph on a 16 dp accent disc (`Kit.iconDisc`).
@immutable
class HairlineBottomBarItem {
  const HairlineBottomBarItem({
    required this.label,
    required this.icon,
    this.onTap,
    this.state = HairlineUiState.idle,
    this.on = false,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onTap;
  final HairlineUiState state;
  final bool on;
}

/// Main-page icon bar (`DESIGN.md`). Icons sit on one line at even fractions
/// of the width. Settings is first by convention. Height is always [HairlineTokens.touch].
class HairlineBottomBar extends StatelessWidget {
  const HairlineBottomBar({required this.items, super.key});

  /// Settings first, then the page's other controls.
  factory HairlineBottomBar.withSettings({
    required VoidCallback onSettings,
    List<HairlineBottomBarItem> rest = const [],
    HairlineUiState settingsState = HairlineUiState.idle,
    String settingsLabel = 'Settings',
    Key? key,
  }) {
    return HairlineBottomBar(
      key: key,
      items: [
        HairlineBottomBarItem(
          label: settingsLabel,
          icon: const HairlineSettingsIcon(),
          onTap: onSettings,
          state: settingsState,
        ),
        ...rest,
      ],
    );
  }

  final List<HairlineBottomBarItem> items;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.stableLayout);
    assert(HairlineRules.modeAgnostic);
    assert(HairlineRules.fullyFree);
    return HairlineSlot(
      minHeight: HairlineTokens.touch,
      child: SizedBox(
        height: HairlineTokens.touch,
        width: double.infinity,
        child: Row(
          children: [
            for (final item in items)
              Expanded(child: _BottomBarButton(item: item)),
          ],
        ),
      ),
    );
  }
}

class _BottomBarButton extends StatelessWidget {
  const _BottomBarButton({required this.item});

  final HairlineBottomBarItem item;

  @override
  Widget build(BuildContext context) {
    final paint = HairlineStatePaint.of(item.state);
    final enabled = paint.enabled && item.onTap != null;
    final on =
        item.on ||
        item.state == HairlineUiState.active ||
        item.state == HairlineUiState.selected;
    final p = context.hairline;
    return HairlineState(
      state: item.state,
      child: Center(
        child: HairlinePressable(
          shape: HairlineHitShape.circle,
          onTap: enabled ? item.onTap : null,
          label: item.label,
          wash: on && paint.enabled ? p.onAccentText : null,
          visualPadding: const EdgeInsets.all(
            (HairlineTokens.touch - HairlineTokens.iconDisc * 2) / 2,
          ),
          child: HairlineIconDisc(
            on: on && paint.enabled,
            child: IconTheme(
              data: IconThemeData(
                color: !paint.enabled
                    ? p.line
                    : on
                    ? p.onAccentText
                    : p.dim,
              ),
              child: item.icon,
            ),
          ),
        ),
      ),
    );
  }
}
