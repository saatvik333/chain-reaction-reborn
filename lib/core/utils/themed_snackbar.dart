import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:flutter/material.dart';

/// Shows a consistently styled [SnackBar] that respects the current theme.
///
/// When [isError] is true the snackbar uses a red background with white text.
/// Otherwise it uses the theme foreground color with theme background text.
void showThemedSnackBar(
  BuildContext context, {
  required String message,
  required ThemeState theme,
  bool isError = false,
  Duration duration = const Duration(seconds: 2),
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(color: isError ? Colors.white : theme.bg),
      ),
      backgroundColor: isError ? Colors.red : theme.fg,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(AppDimensions.paddingM),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      ),
    ),
  );
}
