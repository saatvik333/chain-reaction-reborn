# hairline

Flutter widgets and themes that reproduce [Hairline](https://github.com/saatvik333/hairline), Saatvik Sharma's Android design system (Apache-2.0). Tokens, derivation, type sizes, spacing and components follow the Java sources (`Palette`, `Kit`, `SettingsPage`, `Motion`, `Themes`).

## Fonts

Rubik Light (300) and Regular (400) are bundled from the Hairline repository. They stay under the SIL Open Font License 1.1; see `assets/fonts/OFL.txt` and `NOTICE`.

The fonts may be bundled with this software. They may not be sold by themselves. The Reserved Font Name is Rubik. Full license text: `assets/fonts/OFL.txt`.

## Rules inherited by every surface

`HairlineRules` is the contract. Screens do not special-case a game mode.

1. **Almost no layout shift.** `HairlineSlot` and `HairlineStatus` keep a minimum height. Scrolling pages wrap and stack; they do not shrink labels. Controls grow with large text instead of clipping.
2. **Minimal language.** `hairlineTheme` turns off splash, elevation, cards, and tooltips. Surfaces use `HairlinePalette` only: hairlines, one accent, circles and pills, a 480 dp column.
3. **Explicit states.** `HairlineUiState` is loading, empty, error, idle, active, disabled, or selected. `HairlineStatePaint` says whether the control is interactive and whether the second line is an alert.
4. **Same rules on every surface.** `HairlineSurface`, `HairlinePage`, `HairlineInstrumentPage` and `HairlineSettingsPage` share the scope. The package has no player-count or AI-difficulty branch.

The kit is free. `HairlineRules.fullyFree` and `HairlineRules.themesUngated` mean there is no purchase, tip, paywall, lock, or upsell API. Every theme swatch is selectable. An optional Buy Me a Coffee control is a plain outbound link (`HairlineCoffeeLink`), never a purchase or a fallback nag.

Caption is `HairlineTokens.CAPTION` (12 sp). Spacing uses `HairlineTokens.pad` and `HairlineTokens.gap`. Game surfaces that Java Hairline left to the app are `HairlineBottomBar`, `HairlineMenu` / `HairlineMenuPage`, `HairlineHud`, `HairlineShop` / `HairlineShopPage` / `HairlineThemeShop`, `HairlineField`, `HairlineList`, and `HairlineTabs`. Overlay motion is `HairlineMotion.overlay`. They share `HairlineSurface`, the 480 dp column, Rubik, and `HairlineUiState`. `HairlineShop` is a free list only: no price, lock, or purchase.

## Usage

```dart
import 'package:hairline/hairline.dart';

HairlineScope(
  palette: HairlinePalettes.aurum,
  child: HairlineSettingsPage(
    rows: [
      HairlineSegmentedRow(
        label: 'Step',
        sub: 'Each tap adds this much',
        options: const ['1', '5', '10'],
        selected: 1,
        onSelected: (_) {},
      ),
      HairlineToggleRow(
        label: 'Haptic feedback',
        value: true,
        onChanged: (_) {},
      ),
      HairlineThemesRow(
        selected: 0,
        onSelected: (_) {},
      ),
    ],
  ),
)
```
