import 'package:flutter/material.dart';

import 'scope.dart';
import 'tokens.dart';

/// Opens a flat zero-elevation Hairline modal bottom sheet (`Kit.sheet`).
///
/// Captures the caller's [HairlineScope] so the sheet keeps the active theme,
/// motion scale, and haptic callback, while scrolling content inside the sheet
/// follows the full system font scale.
Future<T?> showHairlineSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final parent = HairlineScope.of(context);
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: HairlineTokens.sheetScrim),
    elevation: 0,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    builder: (sheetContext) {
      final p = parent.palette;
      final incoming =
          parent.textScaler ?? MediaQuery.textScalerOf(sheetContext);
      return HairlineScope(
        palette: p,
        motion: parent.motion,
        fullText: true,
        textScaler: incoming,
        onHaptic: parent.onHaptic,
        child: MediaQuery(
          data: MediaQuery.of(sheetContext)
              .copyWith(textScaler: TextScaler.noScaling),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: HairlineTokens.column + HairlineTokens.columnMargin * 2,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(HairlineTokens.sheetRadius),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            width: 32,
                            height: 3,
                            decoration: BoxDecoration(
                              color: p.line,
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: HairlineTokens.gap),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              HairlineTokens.columnMargin,
                              HairlineTokens.gap,
                              HairlineTokens.columnMargin,
                              HairlineTokens.pad + HairlineTokens.gap,
                            ),
                            child: builder(sheetContext),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
