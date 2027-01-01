import 'package:flutter/widgets.dart';

import 'components.dart';
import 'glyphs.dart';
import 'hits.dart';
import 'page.dart';
import 'pressable.dart';
import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'text.dart';
import 'tokens.dart';

/// One ruled menu row. The same row paints every [HairlineUiState].
@immutable
class HairlineMenuItem {
  const HairlineMenuItem({
    required this.label,
    this.sub,
    this.onTap,
    this.state = HairlineUiState.idle,
    this.trailing,
  });

  final String label;
  final String? sub;
  final VoidCallback? onTap;
  final HairlineUiState state;
  final Widget? trailing;
}

/// Ruled menu column: label, optional second line, hairlines, 480 dp max.
/// Used for home, pause, winner and any other choice list. Mode-agnostic.
class HairlineMenu extends StatelessWidget {
  const HairlineMenu({required this.items, super.key});

  final List<HairlineMenuItem> items;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.stableLayout);
    assert(HairlineRules.explicitStates);
    assert(HairlineRules.modeAgnostic);
    if (items.isEmpty) {
      return const HairlineStatus(
        label: 'Menu',
        state: HairlineUiState.empty,
        message: 'Nothing to choose',
      );
    }
    return HairlineColumn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: hairlineRuled([
          for (final item in items) _MenuRow(item: item),
        ]),
      ),
    );
  }
}

/// Header plus a scrolling [HairlineMenu]. Same surface rules as settings.
class HairlineMenuPage extends StatelessWidget {
  const HairlineMenuPage({
    required this.title,
    required this.items,
    this.onBack,
    super.key,
  });

  final String title;
  final List<HairlineMenuItem> items;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return HairlinePage(
      title: title,
      onBack: onBack,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: HairlineTokens.settingsListStart,
          bottom: HairlineTokens.settingsListEnd,
        ),
        child: HairlineMenu(items: items),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});

  final HairlineMenuItem item;

  @override
  Widget build(BuildContext context) {
    final paint = HairlineStatePaint.of(item.state);
    final p = context.hairline;
    final selected = item.state == HairlineUiState.selected;
    return HairlineState(
      state: item.state,
      child: HairlinePressable(
        shape: HairlineHitShape.area,
        onTap: paint.enabled ? item.onTap : null,
        label: item.sub == null ? item.label : '${item.label}. ${item.sub}',
        child: HairlineSlot(
          state: item.state,
          minHeight: HairlineTokens.touch + HairlineTokens.pad,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad),
            child: Row(
              children: [
                Expanded(
                  child: HairlineRowText(
                    label: item.label,
                    sub: item.sub,
                    subAccent: paint.secondLineIsAlert,
                  ),
                ),
                if (item.trailing != null) ...[
                  const SizedBox(width: HairlineTokens.pad),
                  item.trailing!,
                ] else if (selected)
                  HairlineRadio(t: 1)
                else
                  HairlineChevron(dir: 1, color: paint.enabled ? p.dim : p.line),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
