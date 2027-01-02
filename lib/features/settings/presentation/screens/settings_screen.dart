import 'dart:async';

import 'package:chain_reaction/core/services/haptic/haptic_service.dart';
import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/providers/player_names_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// Play options for a match: appearance, feel, names, reset, then theme.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _askingReset = false;
  bool _resetDone = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final notifier = ref.read(themeProvider.notifier);
    final names = ref.watch(playerNamesProvider);
    final l10n = AppLocalizations.of(context)!;
    final palettes = theme.swatchPalettes;
    final selected = AppThemes.all.indexWhere(
      (t) => t.name == theme.currentTheme.name,
    );
    return HairlinePage(
      title: l10n.settingsTitle,
      onBack: () {
        if (context.canPop()) {
          context.pop();
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: HairlineTokens.pad,
          bottom: HairlineTokens.settingsListEnd,
        ),
        child: HairlineColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _labeled(
                l10n.themeModeTitle,
                l10n.appearanceSubtitle,
                HairlineTabs(
                  options: [
                    l10n.themeModeSystem,
                    l10n.themeModeLight,
                    l10n.themeModeDark,
                  ],
                  selected: theme.themeMode.index,
                  onSelected: (i) => notifier.setThemeMode(ThemeMode.values[i]),
                ),
              ),
              const HairlineRule(),
              _labeled(
                l10n.feelLabel,
                l10n.feelSubtitle,
                HairlineList(
                  children: [
                    if (HapticService.isSupported)
                      _toggle(
                        l10n.hapticFeedback,
                        l10n.hapticFeedbackSubtitle,
                        theme.isHapticOn,
                        (v) => notifier.setHapticOn(value: v),
                      ),
                    _toggle(
                      l10n.orbSpin,
                      l10n.orbSpinSubtitle,
                      theme.isAtomRotationOn,
                      (v) => notifier.setAtomRotationOn(value: v),
                    ),
                    _toggle(
                      l10n.orbShake,
                      l10n.orbShakeSubtitle,
                      theme.isAtomVibrationOn,
                      (v) => notifier.setAtomVibrationOn(value: v),
                    ),
                    _toggle(
                      l10n.orbPulse,
                      l10n.orbPulseSubtitle,
                      theme.isAtomBreathingOn,
                      (v) => notifier.setAtomBreathingOn(value: v),
                    ),
                    _toggle(
                      l10n.cellHighlight,
                      l10n.cellHighlightSubtitle,
                      theme.isCellHighlightOn,
                      (v) => notifier.setCellHighlightOn(value: v),
                    ),
                  ],
                ),
              ),
              const HairlineRule(),
              _labeled(
                l10n.playerNamesLabel,
                l10n.playerNamesSubtitle,
                HairlineList(
                  children: [
                    for (final (i, color) in theme.playerColors.indexed)
                      _PlayerNameRow(
                        index: i + 1,
                        name: names.displayName(i + 1, l10n),
                        color: color,
                      ),
                  ],
                ),
              ),
              const HairlineRule(),
              HairlineState(
                state: _askingReset
                    ? HairlineUiState.active
                    : _resetDone
                    ? HairlineUiState.selected
                    : HairlineUiState.idle,
                child: _resetBlock(l10n, notifier),
              ),
              const HairlineRule(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: HairlineTokens.pad,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HairlineTokens.pad,
                      ),
                      child: HairlineRowText(
                        label: l10n.themeSettingLabel,
                        sub: l10n.themeSettingSubtitle,
                      ),
                    ),
                    const SizedBox(height: HairlineTokens.swatchAbove),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HairlineTokens.pad,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: HairlineTokens.swatchGapMin,
                        runSpacing: HairlineTokens.swatchGapMin,
                        children: [
                          for (var i = 0; i < palettes.length; i++)
                            HairlineSwatch(
                              theme: palettes[i],
                              selected: i == selected,
                              label: l10n.themeLabel(AppThemes.all[i].name),
                              onTap: () => notifier.setTheme(AppThemes.all[i]),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labeled(String label, String sub, Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HairlineTokens.pad),
            child: HairlineRowText(label: label, sub: sub),
          ),
          const SizedBox(height: HairlineTokens.labelControlGap),
          child,
        ],
      ),
    );
  }

  Widget _toggle(
    String label,
    String sub,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return HairlinePressable(
      shape: HairlineHitShape.area,
      onTap: () => onChanged(!value),
      label: '$label, $sub',
      role: HairlineRole.toggle,
      toggled: value,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HairlineTokens.pad,
          vertical: HairlineTokens.pad,
        ),
        child: Row(
          children: [
            Expanded(
              child: HairlineRowText(label: label, sub: sub),
            ),
            const SizedBox(width: HairlineTokens.pad),
            HairlineToggle(t: value ? 1 : 0),
          ],
        ),
      ),
    );
  }

  Widget _resetBlock(AppLocalizations l10n, ThemeNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HairlineTokens.pad),
            child: HairlineRowText(
              label: l10n.resetSettings,
              sub: l10n.resetSettingsSubtitle,
            ),
          ),
          if (!_askingReset && _resetDone) ...[
            const SizedBox(height: HairlineTokens.subGap),
            Text(
              l10n.settingsResetDone,
              style: HairlineType.sub.copyWith(
                fontSize: context.hairlineSp(HairlineTokens.sub),
                color: context.hairline.accentText,
                height: HairlineTokens.subLineHeight,
              ),
            ),
          ],
          const SizedBox(height: HairlineTokens.labelControlGap),
          if (_askingReset)
            _ResetHoldButton(
              ask: l10n.resetSettingsAsk,
              hold: l10n.resetSettingsHold,
              onConfirm: () async {
                ref.read(playerNamesProvider.notifier).resetNames();
                await notifier.resetSettings();
                if (!mounted) return;
                setState(() {
                  _askingReset = false;
                  _resetDone = true;
                });
              },
            )
          else
            _widePill(
              label: l10n.resetSettingsConfirm,
              onTap: () => setState(() {
                _askingReset = true;
                _resetDone = false;
              }),
            ),
        ],
      ),
    );
  }

  Widget _widePill({
    required String label,
    required VoidCallback onTap,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return HairlinePill(
          label: label,
          maxWidth: constraints.maxWidth,
          onTap: onTap,
        );
      },
    );
  }
}

/// After Reset, the same pill asks and waits for a five-second hold.
class _ResetHoldButton extends StatefulWidget {
  const _ResetHoldButton({
    required this.ask,
    required this.hold,
    required this.onConfirm,
  });

  final String ask;
  final String hold;
  final Future<void> Function() onConfirm;

  static const Duration holdFor = Duration(seconds: 5);

  @override
  State<_ResetHoldButton> createState() => _ResetHoldButtonState();
}

class _ResetHoldButtonState extends State<_ResetHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold;
  Timer? _timer;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _hold = AnimationController(
      vsync: this,
      duration: _ResetHoldButton.holdFor,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hold.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_confirmed) return;
    _confirmed = true;
    _timer?.cancel();
    await widget.onConfirm();
  }

  void _startHold() {
    if (_confirmed) return;
    _timer?.cancel();
    _timer = Timer(_ResetHoldButton.holdFor, () => unawaited(_confirm()));
    unawaited(_hold.forward(from: 0));
  }

  void _cancelHold() {
    if (_confirmed) return;
    _timer?.cancel();
    _hold
      ..stop()
      ..reset();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final askSize = context.hairlineSp(HairlineTokens.control);
    final holdSize = context.hairlineSp(HairlineTokens.sub);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          width: width,
          child: Listener(
            onPointerDown: (_) => _startHold(),
            onPointerUp: (_) => _cancelHold(),
            onPointerCancel: (_) => _cancelHold(),
            child: HairlinePressable(
              onTap: () {},
              label: '${widget.ask} ${widget.hold}',
              child: AnimatedBuilder(
                animation: _hold,
                builder: (context, _) {
                  return ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: HairlineTokens.touch,
                    ),
                    child: CustomPaint(
                      painter: _HoldFillPainter(
                        t: _hold.value,
                        fill: p.accent.withValues(alpha: 0.18),
                        border: p.dim.withValues(
                          alpha: HairlineTokens.outlinedPillDimAlpha,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.ask,
                              textAlign: TextAlign.center,
                              style: HairlineType.control.copyWith(
                                fontSize: askSize,
                                color: p.fg,
                              ),
                            ),
                            Text(
                              widget.hold,
                              textAlign: TextAlign.center,
                              style: HairlineType.sub.copyWith(
                                fontSize: holdSize,
                                color: p.dim,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HoldFillPainter extends CustomPainter {
  _HoldFillPainter({
    required this.t,
    required this.fill,
    required this.border,
  });

  final double t;
  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = HairlineTokens.outlinedPillStroke
        ..color = border,
    );
    if (t <= 0) return;
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width * t, size.height),
        Paint()..color = fill,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_HoldFillPainter old) =>
      old.t != t || old.fill != fill || old.border != border;
}

/// One player: colour mark and name. A tap turns the name into a field in
/// the same slot; Enter saves, Escape keeps the old name.
class _PlayerNameRow extends ConsumerStatefulWidget {
  const _PlayerNameRow({
    required this.index,
    required this.name,
    required this.color,
  });

  final int index;
  final String name;
  final Color color;

  @override
  ConsumerState<_PlayerNameRow> createState() => _PlayerNameRowState();
}

class _PlayerNameRowState extends ConsumerState<_PlayerNameRow> {
  final _rowFocus = FocusNode();
  final _fieldFocus = FocusNode();
  final _controller = TextEditingController();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _fieldFocus.addListener(_onFieldFocusChange);
  }

  @override
  void dispose() {
    _fieldFocus.dispose();
    _rowFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _edit() {
    final name = widget.name;
    _controller.value = TextEditingValue(
      text: name,
      selection: TextSelection(baseOffset: 0, extentOffset: name.length),
    );
    setState(() => _editing = true);
  }

  void _onFieldFocusChange() {
    if (!_fieldFocus.hasFocus) _finish(save: true);
  }

  void _finish({required bool save, bool refocus = false}) {
    if (!_editing) return;
    if (save) _save();
    setState(() => _editing = false);
    if (refocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _rowFocus.requestFocus();
      });
    }
  }

  void _save() {
    final text = _controller.text.trim();
    if (text == widget.name) return;
    final defaultName = AppLocalizations.of(
      context,
    )!.defaultPlayerName(widget.index);
    ref
        .read(playerNamesProvider.notifier)
        .updateName(widget.index, text == defaultName ? '' : text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.hairline;
    final style = HairlineType.label.copyWith(
      fontSize: context.hairlineSp(HairlineTokens.label),
      color: p.fg,
    );

    final Widget name;
    if (_editing) {
      name = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _finish(save: false, refocus: true),
        },
        child: Semantics(
          label: l10n.editPlayerTitle(widget.index),
          child: HairlineField(
            inline: true,
            controller: _controller,
            focusNode: _fieldFocus,
            autofocus: true,
            maxLength: kMaxPlayerNameLength,
            hint: l10n.defaultPlayerName(widget.index),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onEditingComplete: () {},
            onSubmitted: (_) => _finish(save: true, refocus: true),
            onTapOutside: (_) => _fieldFocus.unfocus(),
          ),
        ),
      );
    } else {
      name = Text(
        widget.name,
        style: style,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }

    final row = HairlineSlot(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HairlineTokens.pad,
          vertical: HairlineTokens.gap,
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: HairlineTokens.controlH,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.line),
                ),
              ),
            ),
            const SizedBox(width: HairlineTokens.pad),
            Expanded(
              child: HairlineSlot(
                minHeight: HairlineTokens.controlH,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: name,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (_editing) return row;
    return HairlinePressable(
      shape: HairlineHitShape.area,
      focusNode: _rowFocus,
      onTap: _edit,
      label: widget.name,
      child: row,
    );
  }
}
