import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/segmented_pill.dart';
import 'package:chain_reaction/core/services/haptic/haptic_service.dart';
import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/providers/player_names_provider.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Appearance, feedback and orb animations, the players' names, reset, and
/// the colour theme, as one ruled column.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final notifier = ref.read(themeProvider.notifier);
    final names = ref.watch(playerNamesProvider);
    final l10n = AppLocalizations.of(context)!;

    return AppPage(
      title: l10n.settingsTitle,
      rows: [
        _AppearanceRow(
          mode: theme.themeMode,
          onChanged: notifier.setThemeMode,
        ),
        if (HapticService.isSupported)
          SwitchRow(
            label: l10n.hapticFeedback,
            sub: l10n.hapticFeedbackSubtitle,
            value: theme.isHapticOn,
            onChanged: (value) => notifier.setHapticOn(value: value),
          ),
        SwitchRow(
          label: l10n.orbSpin,
          sub: l10n.orbSpinSubtitle,
          value: theme.isAtomRotationOn,
          onChanged: (value) => notifier.setAtomRotationOn(value: value),
        ),
        SwitchRow(
          label: l10n.orbShake,
          sub: l10n.orbShakeSubtitle,
          value: theme.isAtomVibrationOn,
          onChanged: (value) => notifier.setAtomVibrationOn(value: value),
        ),
        SwitchRow(
          label: l10n.orbPulse,
          sub: l10n.orbPulseSubtitle,
          value: theme.isAtomBreathingOn,
          onChanged: (value) => notifier.setAtomBreathingOn(value: value),
        ),
        SwitchRow(
          label: l10n.cellHighlight,
          sub: l10n.cellHighlightSubtitle,
          value: theme.isCellHighlightOn,
          onChanged: (value) => notifier.setCellHighlightOn(value: value),
        ),
        for (final (i, color) in theme.playerColors.indexed)
          _PlayerRow(
            index: i + 1,
            name: names.displayName(i + 1, l10n),
            color: color,
          ),
        ConfirmRow(
          label: l10n.resetSettings,
          actionLabel: l10n.resetSettingsConfirm,
          question: l10n.resetSettingsQuestion,
          keepLabel: l10n.keepSettings,
          confirmLabel: l10n.resetSettingsConfirm,
          doneMessage: l10n.settingsResetDone,
          onConfirm: () async {
            ref.read(playerNamesProvider.notifier).resetNames();
            await notifier.resetSettings();
          },
        ),
        const _ThemeRow(),
      ],
    );
  }
}

/// Follow the OS, always light, or always dark. The choice itself carries
/// the row's name, so assistive technology hears it once, as the group.
class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow({required this.mode, required this.onChanged});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: SettingRow(label: l10n.themeModeTitle)),
        SegmentedPill<ThemeMode>(
          semanticLabel: l10n.themeModeTitle,
          selected: mode,
          onChanged: onChanged,
          options: [
            SegmentedPillOption(
              value: ThemeMode.system,
              label: l10n.themeModeSystem,
            ),
            SegmentedPillOption(
              value: ThemeMode.light,
              label: l10n.themeModeLight,
            ),
            SegmentedPillOption(
              value: ThemeMode.dark,
              label: l10n.themeModeDark,
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingM),
      ],
    );
  }
}

/// One player: their colour and name. Pressed, the name becomes a text
/// field in the same place; Enter or leaving the field saves, Escape keeps
/// the old name.
class _PlayerRow extends ConsumerStatefulWidget {
  const _PlayerRow({
    required this.index,
    required this.name,
    required this.color,
  });

  /// 1-based player index.
  final int index;
  final String name;
  final Color color;

  @override
  ConsumerState<_PlayerRow> createState() => _PlayerRowState();
}

class _PlayerRowState extends ConsumerState<_PlayerRow> {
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
    // Everything selected, so typing replaces the current name.
    _controller.value = TextEditingValue(
      text: name,
      selection: TextSelection(baseOffset: 0, extentOffset: name.length),
    );
    setState(() => _editing = true);
  }

  void _onFieldFocusChange() {
    if (!_fieldFocus.hasFocus) _finish(save: true);
  }

  /// Ends editing. A keyboard ending ([refocus]) puts focus back on the row;
  /// leaving the field leaves focus where the user moved it.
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
    // Typing the default name back is the same as clearing it.
    ref
        .read(playerNamesProvider.notifier)
        .updateName(widget.index, text == defaultName ? '' : text);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;
    final style = AppType.label.copyWith(color: p.fg);

    final Widget name;
    if (_editing) {
      name = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _finish(save: false, refocus: true),
        },
        child: Semantics(
          label: l10n.editPlayerTitle(widget.index),
          child: TextField(
            controller: _controller,
            focusNode: _fieldFocus,
            autofocus: true,
            maxLength: kMaxPlayerNameLength,
            buildCounter: _noCounter,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: style,
            cursorColor: p.accent,
            // Keeps focus until onSubmitted has saved, so the save is not
            // mistaken for leaving the field.
            onEditingComplete: () {},
            onSubmitted: (_) => _finish(save: true, refocus: true),
            onTapOutside: (_) => _fieldFocus.unfocus(),
            decoration: InputDecoration(
              isCollapsed: true,
              hintText: l10n.defaultPlayerName(widget.index),
              hintStyle: AppType.label.copyWith(color: p.dim),
              border: InputBorder.none,
            ),
          ),
        ),
      );
    } else {
      name = Text(widget.name, style: style);
    }

    // The same frame as a SettingRow, so the row keeps its height while the
    // name is edited.
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: SettingRow.minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingSM),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            children: [
              SizedBox.square(
                dimension: AppDimensions.playerIndicatorSize,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: widget.color,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.paddingSM),
              Expanded(child: name),
            ],
          ),
        ),
      ),
    );

    if (_editing) return row;
    return Pressable(
      shape: PressShape.box,
      focusNode: _rowFocus,
      onTap: _edit,
      label: widget.name,
      hint: l10n.editPlayerNameHint,
      child: row,
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required int? maxLength,
    required bool isFocused,
  }) => null;
}

/// The colour theme: its name, and every theme as a swatch. A locked premium
/// swatch opens the Shop.
class _ThemeRow extends ConsumerWidget {
  const _ThemeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(themeProvider);
    final owned = ref.watch(ownedThemesProvider).value ?? const <String>{};
    final unlockAll = ref.watch(debugUnlockAllThemesProvider);
    final current = state.currentTheme;
    final isDark = state.isDarkMode;

    Widget swatch(AppTheme theme) {
      final selected = theme.name == current.name;
      // The theme in use is never shown locked, even before ownership loads.
      final locked =
          theme.isPremium &&
          !selected &&
          !unlockAll &&
          !owned.contains(theme.productId);
      return ThemeSwatch(
        bg: theme.bg(isDark: isDark),
        orbs: theme.playerColors(isDark: isDark).take(3).toList(),
        ink: theme.fg(isDark: isDark),
        selected: selected,
        locked: locked,
        label: locked
            ? l10n.lockedThemeLabel(theme.name)
            : l10n.themeLabel(theme.name),
        onTap: locked
            ? () => context.pushNamed(AppRouteNames.shop)
            : () => ref.read(themeProvider.notifier).setTheme(theme),
      );
    }

    return SettingRow(
      label: l10n.themeSettingLabel,
      sub: current.name,
      below: Wrap(
        spacing: AppDimensions.paddingS,
        runSpacing: AppDimensions.paddingS,
        children: [for (final theme in AppThemes.all) swatch(theme)],
      ),
    );
  }
}
