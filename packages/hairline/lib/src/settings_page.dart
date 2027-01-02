import 'package:flutter/material.dart';

import 'components.dart';
import 'glyphs.dart';
import 'hits.dart';
import 'page.dart';
import 'palette.dart';
import 'pressable.dart';
import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'text.dart';
import 'themes.dart';
import 'tokens.dart';
import 'type.dart';

/// One row of [HairlineSettingsPage]. Layout matches `SettingsPage`.
sealed class HairlineSettingsRow {
  const HairlineSettingsRow({
    required this.label,
    this.sub,
    this.state = HairlineUiState.idle,
  });

  final String label;
  final String? sub;
  final HairlineUiState state;
}

class HairlineSegmentedRow extends HairlineSettingsRow {
  const HairlineSegmentedRow({
    required super.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    super.sub,
    super.state,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;
}

class HairlineToggleRow extends HairlineSettingsRow {
  const HairlineToggleRow({
    required super.label,
    required this.value,
    required this.onChanged,
    super.sub,
    super.state,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
}

class HairlineStepperRow extends HairlineSettingsRow {
  const HairlineStepperRow({
    required super.label,
    required this.value,
    this.onDecrease,
    this.onIncrease,
    super.sub,
    super.state,
  });

  final String value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
}

class HairlineActionsRow extends HairlineSettingsRow {
  const HairlineActionsRow({
    required super.label,
    this.buttons = const [],
    this.filled = -1,
    this.subAccent = false,
    this.onPressed,
    super.sub,
    super.state,
  });

  final List<String> buttons;
  final int filled;
  final bool subAccent;
  final ValueChanged<int>? onPressed;
}

/// Theme swatches. Every listed palette can be selected; the row never
/// filters, locks, or asks for a purchase.
class HairlineThemesRow extends HairlineSettingsRow {
  HairlineThemesRow({
    required this.selected,
    required this.onSelected,
    List<HairlinePalette>? themes,
    super.label = 'Theme',
    super.state,
  }) : themes = themes ?? HairlineThemes.builtIn,
       super(sub: _selectedName(themes ?? HairlineThemes.builtIn, selected));

  final List<HairlinePalette> themes;
  final int selected;
  final ValueChanged<int> onSelected;

  static String? _selectedName(List<HairlinePalette> themes, int selected) {
    if (themes.isEmpty) return null;
    final i = selected < 0
        ? 0
        : selected >= themes.length
        ? themes.length - 1
        : selected;
    return themes[i].name;
  }
}

/// Ruled settings column: 480 dp max, hairlines between rows, full text
/// scale, stack or drop controls under labels instead of shrinking type.
class HairlineSettingsPage extends StatelessWidget {
  const HairlineSettingsPage({
    required this.rows,
    this.title = 'Settings',
    this.onBack,
    super.key,
  });

  final List<HairlineSettingsRow> rows;
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return HairlinePage(
      title: title,
      onBack: onBack,
      child: HairlineSettingsList(rows: rows),
    );
  }
}

/// The scrolling list alone, for a host that draws its own header.
class HairlineSettingsList extends StatefulWidget {
  const HairlineSettingsList({required this.rows, super.key});

  final List<HairlineSettingsRow> rows;

  @override
  State<HairlineSettingsList> createState() => _HairlineSettingsListState();
}

class _HairlineSettingsListState extends State<HairlineSettingsList> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    return HairlineScope(
      palette: p,
      motion: HairlineScope.of(context).motion,
      fullText: true,
      textScaler: HairlineScope.of(context).textScaler,
      onHaptic: HairlineScope.of(context).onHaptic,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final usable = constraints.maxWidth;
          var w = usable - 2 * HairlineTokens.columnMargin;
          if (w > HairlineTokens.column) w = HairlineTokens.column;
          return Stack(
            children: [
              SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.only(
                  top: HairlineTokens.settingsListStart,
                  bottom: HairlineTokens.settingsListEnd,
                ),
                child: Center(
                  child: SizedBox(
                    width: w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: hairlineRuled([
                        for (final row in widget.rows)
                          _SettingsRowView(row: row, width: w),
                      ]),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                bottom: 0,
                width: HairlineTokens.columnMargin,
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, _) {
                    if (!_scroll.hasClients) return const SizedBox.shrink();
                    final pos = _scroll.position;
                    return HairlineScrollThumb(
                      viewExtent: pos.viewportDimension,
                      contentExtent:
                          pos.maxScrollExtent + pos.viewportDimension,
                      scroll: pos.pixels,
                      maxScroll: pos.maxScrollExtent,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsRowView extends StatelessWidget {
  const _SettingsRowView({required this.row, required this.width});

  final HairlineSettingsRow row;
  final double width;

  @override
  Widget build(BuildContext context) {
    final paint = HairlineStatePaint.of(row.state);
    return HairlineState(
      state: row.state,
      child: switch (row) {
        final HairlineSegmentedRow r => _segmented(context, r, paint),
        final HairlineToggleRow r => _toggle(context, r, paint),
        final HairlineStepperRow r => _stepper(context, r, paint),
        final HairlineActionsRow r => _actions(context, r, paint),
        final HairlineThemesRow r => _themes(context, r, paint),
      },
    );
  }

  Widget _pad(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad),
      child: child,
    );
  }

  Widget _segmented(
    BuildContext context,
    HairlineSegmentedRow r,
    HairlineStatePaint paint,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final size = context.hairlineSp(HairlineTokens.control);
    final style = HairlineType.control.copyWith(fontSize: size);
    final stacked = r.options.any((o) {
      final room =
          (width / r.options.length - 12) / HairlineTokens.minSegmentFit;
      return hairlineMeasure(o, style, scaler) > room;
    });
    return _pad(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HairlineRowText(label: r.label, sub: r.sub, maxWidth: width),
          const SizedBox(height: HairlineTokens.labelControlGap),
          if (!stacked)
            HairlineSegmented(
              options: r.options,
              selected: r.selected,
              onSelected: paint.enabled ? r.onSelected : (_) {},
            )
          else
            for (var i = 0; i < r.options.length; i++)
              HairlinePressable(
                shape: HairlineHitShape.area,
                onTap: paint.enabled ? () => r.onSelected(i) : null,
                label: '${r.label}, ${r.options[i]}',
                role: HairlineRole.radio,
                inGroup: true,
                checked: i == r.selected,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _optionH(context),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: HairlineFitText(
                          r.options[i],
                          align: TextAlign.left,
                          maxWidth: width - 40,
                          style: style.copyWith(color: context.hairline.fg),
                        ),
                      ),
                      HairlineRadio(t: i == r.selected ? 1 : 0),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  double _optionH(BuildContext context) {
    final h =
        context.hairlineSp(HairlineTokens.control) *
            HairlineTokens.stackedOptionLine +
        HairlineTokens.stackedOptionExtra;
    return h > HairlineTokens.touch ? h : HairlineTokens.touch;
  }

  Widget _toggle(
    BuildContext context,
    HairlineToggleRow r,
    HairlineStatePaint paint,
  ) {
    final textW = width - HairlineTokens.switchW - 16;
    return HairlinePressable(
      shape: HairlineHitShape.area,
      onTap: paint.enabled ? () => r.onChanged(!r.value) : null,
      label: r.label,
      role: HairlineRole.toggle,
      toggled: r.value,
      child: _pad(
        Row(
          children: [
            Expanded(
              child: HairlineRowText(
                label: r.label,
                sub: r.sub,
                maxWidth: textW,
              ),
            ),
            const SizedBox(width: 16),
            HairlineToggle(t: r.value ? 1 : 0),
          ],
        ),
      ),
    );
  }

  Widget _stepper(
    BuildContext context,
    HairlineStepperRow r,
    HairlineStatePaint paint,
  ) {
    final stepper = HairlineStepper(
      value: r.value,
      onDecrease: paint.enabled ? r.onDecrease : null,
      onIncrease: paint.enabled ? r.onIncrease : null,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = HairlineType.label.copyWith(
      fontSize: context.hairlineSp(HairlineTokens.label),
    );
    final subStyle = HairlineType.sub.copyWith(
      fontSize: context.hairlineSp(HairlineTokens.sub),
    );
    final controlStyle = HairlineType.control.copyWith(
      fontSize: context.hairlineSp(HairlineTokens.control),
    );
    var stepperW = hairlineMeasure(r.value, controlStyle, scaler) + 120;
    if (stepperW < 152) stepperW = 152;
    final room = width - stepperW - 16;
    final oneLine =
        hairlineMeasure(r.label, labelStyle, scaler) <= room &&
        (r.sub == null || hairlineMeasure(r.sub!, subStyle, scaler) <= room);
    return _pad(
      oneLine
          ? Row(
              children: [
                Expanded(
                  child: HairlineRowText(
                    label: r.label,
                    sub: r.sub,
                    maxWidth: room,
                  ),
                ),
                const SizedBox(width: 16),
                stepper,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HairlineRowText(label: r.label, sub: r.sub, maxWidth: width),
                const SizedBox(height: HairlineTokens.labelControlGap),
                stepper,
              ],
            ),
    );
  }

  Widget _actions(
    BuildContext context,
    HairlineActionsRow r,
    HairlineStatePaint paint,
  ) {
    final confirming = r.filled >= 0;
    final scaler = MediaQuery.textScalerOf(context);
    final style = HairlineType.control.copyWith(
      fontSize: context.hairlineSp(HairlineTokens.control),
    );
    var tw = 0.0;
    for (final b in r.buttons) {
      final m = hairlineMeasure(b, style, scaler);
      if (m > tw) tw = m;
    }
    final minW = confirming ? 88.0 : 72.0;
    final pad = confirming ? 48.0 : 40.0;
    var buttonW = tw + pad;
    if (buttonW < minW) buttonW = minW;
    final n = r.buttons.length;
    var all = n == 0 ? 0.0 : n * buttonW + (n - 1) * 8;
    if (n > 0 && all > width) {
      buttonW = (width - (n - 1) * 8) / n;
      all = width;
    }
    final room = width - all - 16;
    final under = confirming || (n > 0 && room < width / 2);
    final buttons = [
      for (var i = 0; i < n; i++)
        HairlinePill(
          label: r.buttons[i],
          filled: i == r.filled,
          maxWidth: buttonW,
          onTap: paint.enabled && r.onPressed != null
              ? () => r.onPressed!(i)
              : null,
        ),
    ];
    final text = HairlineRowText(
      label: r.label,
      sub: r.sub,
      subAccent: r.subAccent || paint.secondLineIsAlert,
      maxWidth: under || n == 0 ? width : room,
    );
    return _pad(
      under || n == 0
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                text,
                if (n > 0) ...[
                  const SizedBox(height: HairlineTokens.labelControlGap),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      children: buttons,
                    ),
                  ),
                ],
              ],
            )
          : Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 16),
                Wrap(spacing: 8, children: buttons),
              ],
            ),
    );
  }

  Widget _themes(
    BuildContext context,
    HairlineThemesRow r,
    HairlineStatePaint paint,
  ) {
    assert(HairlineRules.themesUngated);
    final n = r.themes.length;
    var d = n == 0 ? 0.0 : (width - (n - 1) * HairlineTokens.swatchGapMin) / n;
    if (d > HairlineTokens.swatchMax) d = HairlineTokens.swatchMax;
    final gap = n > 1
        ? ((width - n * d) / (n - 1)).clamp(
            HairlineTokens.swatchGapMin,
            HairlineTokens.swatchGapMax,
          )
        : 0.0;
    return _pad(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HairlineRowText(label: r.label, sub: r.sub, maxWidth: width),
          const SizedBox(height: HairlineTokens.swatchAbove),
          if (n > 0)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: HairlineTokens.swatchGapMin,
              children: [
                for (var i = 0; i < n; i++)
                  HairlineSwatch(
                    theme: r.themes[i],
                    selected: i == r.selected,
                    radius: d / 2,
                    onTap: paint.enabled ? () => r.onSelected(i) : null,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
