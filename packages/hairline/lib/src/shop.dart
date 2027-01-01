import 'package:flutter/widgets.dart';

import 'components.dart';
import 'page.dart';
import 'palette.dart';
import 'rules.dart';
import 'state_widgets.dart';
import 'themes.dart';
import 'tokens.dart';

/// One free shop row. There is no price, product id, restore, or lock.
@immutable
class HairlineShopItem {
  const HairlineShopItem({
    required this.label,
    this.sub,
    this.onSelect,
    this.state = HairlineUiState.idle,
    this.theme,
  });

  final String label;
  final String? sub;
  final VoidCallback? onSelect;
  final HairlineUiState state;

  /// Optional palette preview. A tap selects it; it is never gated.
  final HairlinePalette? theme;
}

/// A single optional outbound support link. Not a purchase and not a nag.
@immutable
class HairlineCoffeeLink {
  const HairlineCoffeeLink({
    required this.onOpen,
    this.label = 'Buy Me a Coffee',
    this.state = HairlineUiState.idle,
  });

  final VoidCallback onOpen;
  final String label;
  final HairlineUiState state;
}

/// Free content list. Selecting a row uses or applies it. Optional
/// [coffee] is drawn last as a plain outbound link.
class HairlineShop extends StatelessWidget {
  const HairlineShop({
    required this.items,
    this.coffee,
    super.key,
  });

  final List<HairlineShopItem> items;
  final HairlineCoffeeLink? coffee;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.fullyFree);
    assert(HairlineRules.themesUngated);
    assert(HairlineRules.coffeeIsOutboundLink);
    assert(HairlineRules.explicitStates);
    if (items.isEmpty && coffee == null) {
      return const HairlineStatus(
        label: 'Shop',
        state: HairlineUiState.empty,
        message: 'Nothing to show',
      );
    }
    return HairlineColumn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: hairlineRuled([
          for (final item in items) _ShopRow(item: item),
          if (coffee != null) _CoffeeRow(link: coffee!),
        ]),
      ),
    );
  }
}

/// Header plus a scrolling free shop. Same column and states as settings.
class HairlineShopPage extends StatelessWidget {
  const HairlineShopPage({
    required this.items,
    this.title = 'Shop',
    this.onBack,
    this.coffee,
    super.key,
  });

  final List<HairlineShopItem> items;
  final String title;
  final VoidCallback? onBack;
  final HairlineCoffeeLink? coffee;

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
        child: HairlineShop(items: items, coffee: coffee),
      ),
    );
  }
}

/// Built-in theme shop: every Hairline theme, all free, all selectable.
class HairlineThemeShop extends StatelessWidget {
  const HairlineThemeShop({
    required this.selected,
    required this.onSelected,
    this.coffee,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onSelected;
  final HairlineCoffeeLink? coffee;

  @override
  Widget build(BuildContext context) {
    final themes = HairlineThemes.builtIn;
    return HairlineShop(
      coffee: coffee,
      items: [
        for (var i = 0; i < themes.length; i++)
          HairlineShopItem(
            label: themes[i].name,
            sub: i == selected ? 'Selected' : 'Free',
            theme: themes[i],
            state: i == selected
                ? HairlineUiState.selected
                : HairlineUiState.idle,
            onSelect: () => onSelected(i),
          ),
      ],
    );
  }
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.item});

  final HairlineShopItem item;

  @override
  Widget build(BuildContext context) {
    final paint = HairlineStatePaint.of(item.state);
    return HairlineStatus(
      label: item.label,
      state: item.state == HairlineUiState.idle && item.theme != null
          ? HairlineUiState.idle
          : item.state,
      message: item.sub,
      actionLabel: item.state == HairlineUiState.selected ? 'Selected' : 'Use',
      onAction: paint.enabled ? item.onSelect : null,
    );
  }
}

class _CoffeeRow extends StatelessWidget {
  const _CoffeeRow({required this.link});

  final HairlineCoffeeLink link;

  @override
  Widget build(BuildContext context) {
    return HairlineStatus(
      label: link.label,
      state: link.state,
      message: 'Opens in a browser',
      actionLabel: 'Open',
      onAction: HairlineStatePaint.of(link.state).enabled ? link.onOpen : null,
    );
  }
}
