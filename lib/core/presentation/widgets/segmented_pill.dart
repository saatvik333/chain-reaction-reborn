import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:flutter/material.dart';

/// One choice of a [SegmentedPill].
class SegmentedPillOption<T> {
  const SegmentedPillOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// One choice among a few short options, all visible in a hairline capsule;
/// the accent thumb glides to the chosen one.
///
/// When the labels would not fit side by side (large text, narrow screens)
/// the options stack, one full-width target per line with a radio mark at
/// its end, so text is never clipped or shrunk. Each option is a radio for
/// assistive technology, in a group named [semanticLabel].
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
    super.key,
  }) : assert(options.length > 1, 'A choice needs at least two options');

  final List<SegmentedPillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String semanticLabel;

  /// Gap between the track and the thumb.
  static const double _inset = 4;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context);
    final selectedIndex = options.indexWhere((o) => o.value == selected);
    final duration = context.motion(AppDimensions.controlMotionMs);
    final height =
        scaler.scale(AppType.control.fontSize!) + 28 <
            AppDimensions.controlHeight
        ? AppDimensions.controlHeight
        : scaler.scale(AppType.control.fontSize!) + 28;

    void choose(T value) {
      if (value != selected) onChanged(value);
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final share = width / options.length;
          final fits = options.every(
            (o) =>
                _labelWidth(context, o.label) + 2 * AppDimensions.paddingSM <=
                share - 2 * _inset,
          );

          if (!fits) {
            return Column(
              children: [
                for (final (i, option) in options.indexed)
                  Pressable(
                    shape: PressShape.box,
                    onTap: () => choose(option.value),
                    label: option.label,
                    inGroup: true,
                    checked: i == selectedIndex,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppDimensions.controlHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.paddingS,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.label,
                                style: AppType.control.copyWith(color: p.fg),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.paddingSM),
                            RadioMark(selected: i == selectedIndex),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }

          return SizedBox(
            height: height,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(color: p.line),
                ),
              ),
              child: Stack(
                children: [
                  if (selectedIndex >= 0)
                    AnimatedPositionedDirectional(
                      duration: duration,
                      curve: const ApproachCurve(),
                      start: selectedIndex * share + _inset,
                      top: _inset,
                      width: share - 2 * _inset,
                      height: height - 2 * _inset,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: p.accent,
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      for (final (i, option) in options.indexed)
                        SizedBox(
                          width: share,
                          height: height,
                          child: Padding(
                            padding: const EdgeInsets.all(_inset),
                            child: Pressable(
                              onTap: () => choose(option.value),
                              label: option.label,
                              inGroup: true,
                              checked: i == selectedIndex,
                              child: Center(
                                child: TweenAnimationBuilder<Color?>(
                                  tween: ColorTween(
                                    end: i == selectedIndex
                                        ? p.onAccentText
                                        : p.fg,
                                  ),
                                  duration: duration,
                                  curve: const ApproachCurve(),
                                  builder: (context, color, _) => Text(
                                    option.label,
                                    maxLines: 1,
                                    style: AppType.control.copyWith(
                                      color: color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static double _labelWidth(BuildContext context, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: AppType.control),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
