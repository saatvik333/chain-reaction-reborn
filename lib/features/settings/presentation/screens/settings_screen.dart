import 'dart:async';
import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/presentation/widgets/edit_player_dialog.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/presentation/widgets/responsive_container.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/core/utils/fluid_dialog.dart';
import 'package:chain_reaction/features/game/presentation/providers/player_names_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final playerNamesState = ref.watch(playerNamesProvider);
    final l10n = AppLocalizations.of(context)!;

    return ColoredBox(
      color: themeState.bg,
      child: ResponsiveContainer(
        child: Scaffold(
          backgroundColor: themeState.bg,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: themeState.fg,
                size: AppDimensions.iconM,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              l10n.settingsTitle,
              style: TextStyle(
                color: themeState.fg,
                fontSize: AppDimensions.fontXL,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingL,
                  vertical: AppDimensions.paddingM,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('GENERAL', themeState),
                    const SizedBox(height: AppDimensions.paddingL),
                    _buildToggleRow(
                      l10n.darkMode,
                      l10n.darkModeSubtitle,
                      value: themeState.isDarkMode,
                      onChanged: themeNotifier.setDarkMode,
                      theme: themeState,
                    ),

                    const SizedBox(height: AppDimensions.paddingL),
                    _buildToggleRow(
                      l10n.hapticFeedback,
                      l10n.hapticFeedbackSubtitle,
                      value: themeState.isHapticOn,
                      onChanged: themeNotifier.setHapticOn,
                      theme: themeState,
                    ),

                    const SizedBox(height: AppDimensions.paddingXL),
                    Divider(color: themeState.border, thickness: 1),
                    const SizedBox(height: AppDimensions.paddingXL),

                    _buildSectionHeader('VISUALS & ANIMATION', themeState),
                    const SizedBox(height: AppDimensions.paddingL),
                    _buildToggleRow(
                      l10n.atomRotation,
                      l10n.atomRotationSubtitle,
                      value: themeState.isAtomRotationOn,
                      onChanged: themeNotifier.setAtomRotationOn,
                      theme: themeState,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                    _buildToggleRow(
                      l10n.atomVibration,
                      l10n.atomVibrationSubtitle,
                      value: themeState.isAtomVibrationOn,
                      onChanged: themeNotifier.setAtomVibrationOn,
                      theme: themeState,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                    _buildToggleRow(
                      l10n.atomBreathing,
                      l10n.atomBreathingSubtitle,
                      value: themeState.isAtomBreathingOn,
                      onChanged: themeNotifier.setAtomBreathingOn,
                      theme: themeState,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                    _buildToggleRow(
                      l10n.cellHighlight,
                      l10n.cellHighlightSubtitle,
                      value: themeState.isCellHighlightOn,
                      onChanged: themeNotifier.setCellHighlightOn,
                      theme: themeState,
                    ),

                    const SizedBox(height: AppDimensions.paddingXL),
                    Divider(color: themeState.border, thickness: 1),
                    const SizedBox(height: AppDimensions.paddingXL),

                    _buildSectionHeader(l10n.playerSettingsHeader, themeState),
                    const SizedBox(height: AppDimensions.paddingL),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth < 480
                            ? 1
                            : 2;
                        final childAspectRatio = crossAxisCount == 1
                            ? 4.0
                            : 2.5;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: AppDimensions.paddingM,
                                mainAxisSpacing: AppDimensions.paddingM,
                                childAspectRatio: childAspectRatio,
                              ),
                          itemCount: themeState.playerColors.length,
                          itemBuilder: (context, index) {
                            final playerIndex = index + 1;
                            return _buildPlayerSettingItem(
                              playerIndex,
                              themeState.playerColors[index],
                              themeState,
                              playerNamesState.getName(playerIndex),
                              context,
                              l10n,
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.paddingXL),
                    PillButton(
                      text: l10n.resetSettings,
                      onTap: () async {
                        // Reset player names
                        ref.read(playerNamesProvider.notifier).resetNames();
                        // Reset all app settings (theme, visuals)
                        await ref.read(themeProvider.notifier).resetSettings();
                      },
                      width: double.infinity,
                      type: PillButtonType.destructive,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeState theme) {
    return Text(
      title,
      style: TextStyle(
        color: theme.subtitle,
        fontSize: AppDimensions.fontXS,
        fontWeight: FontWeight.bold,
        letterSpacing: AppDimensions.letterSpacingHeader,
      ),
    );
  }

  Widget _buildToggleRow(
    String title,
    String subtitle, {
    required bool value,
    required void Function({required bool value}) onChanged,
    required ThemeState theme,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: theme.fg,
                  fontSize: AppDimensions.fontM,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingXS),
              Text(
                subtitle,
                style: TextStyle(
                  color: theme.subtitle,
                  fontSize: AppDimensions.fontS,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: (newValue) => onChanged(value: newValue),
          activeColor: theme.fg,
        ),
      ],
    );
  }

  Widget _buildPlayerSettingItem(
    int playerIndex,
    Color color,
    ThemeState theme,
    String playerName,
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return Semantics(
      button: true,
      label: l10n.editPlayerName(playerName),
      child: GestureDetector(
        onTap: () {
          unawaited(
            showFluidDialog<void>(
              context: context,
              barrierColor: Colors.black.withValues(alpha: 0.8),
              builder: (context) => EditPlayerDialog(playerIndex: playerIndex),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            border: Border.all(color: theme.border),
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.colorCircleSize,
                height: AppDimensions.colorCircleSize,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  playerName,
                  style: TextStyle(
                    color: theme.fg,
                    fontSize: AppDimensions.fontM,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
