import 'package:flutter/widgets.dart';

import 'scope.dart';
import 'tokens.dart';
import 'type.dart';

/// Text fitting and wrapping that match `Kit.fitLine`, `wrapped` and `drawLines`.

double hairlineMeasure(String s, TextStyle style, TextScaler scaler) {
  final painter = TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final w = painter.width;
  painter.dispose();
  return w;
}

/// Shrink [style] so [s] fits [maxW].
TextStyle hairlineFitStyle(
  String s,
  TextStyle style,
  double maxW,
  TextScaler scaler,
) {
  final size = style.fontSize ?? HairlineTokens.control;
  if (maxW <= 0) return style;
  final w = hairlineMeasure(s, style, scaler);
  if (w > maxW && w > 0) {
    return style.copyWith(fontSize: size * maxW / w);
  }
  return style;
}

/// Break [s] at spaces onto as many lines as it needs, at most [maxLines].
List<String> hairlineParagraph(
  String s,
  TextStyle style,
  double maxW,
  TextScaler scaler, {
  int maxLines = HairlineTokens.maxLines,
}) {
  if (s.isEmpty) return const [];
  final lines = <String>[];
  var start = 0;
  final len = s.length;
  while (start < len) {
    if (lines.length == maxLines - 1 ||
        hairlineMeasure(s.substring(start), style, scaler) <= maxW) {
      lines.add(s.substring(start));
      break;
    }
    var cut = -1;
    for (var i = s.indexOf(' ', start + 1); i > 0; i = s.indexOf(' ', i + 1)) {
      if (hairlineMeasure(s.substring(start, i), style, scaler) <= maxW) {
        cut = i;
      } else {
        break;
      }
    }
    if (cut < 0) cut = s.indexOf(' ', start + 1);
    if (cut < 0) {
      lines.add(s.substring(start));
      break;
    }
    lines.add(s.substring(start, cut));
    start = cut + 1;
  }
  return lines;
}

/// At most two lines. Prefers a sentence break when both halves fit.
({String first, String? second}) hairlineWrapTwo(
  String s,
  TextStyle style,
  double maxW,
  TextScaler scaler,
) {
  if (hairlineMeasure(s, style, scaler) <= maxW) {
    return (first: s, second: null);
  }
  var cut = -1;
  for (var i = s.indexOf(' '); i > 0; i = s.indexOf(' ', i + 1)) {
    if (hairlineMeasure(s.substring(0, i), style, scaler) <= maxW) {
      cut = i;
    } else {
      break;
    }
  }
  for (var i = s.indexOf('. '); i > 0; i = s.indexOf('. ', i + 1)) {
    if (hairlineMeasure(s.substring(0, i + 1), style, scaler) <= maxW &&
        hairlineMeasure(s.substring(i + 2), style, scaler) <= maxW) {
      cut = i + 1;
      break;
    }
  }
  if (cut < 0) return (first: s, second: null);
  return (first: s.substring(0, cut), second: s.substring(cut + 1));
}

/// One line, shrunk to [maxW] (`Kit.fitCentered` / `fitLine`).
class HairlineFitText extends StatelessWidget {
  const HairlineFitText(
    this.text, {
    required this.style,
    this.maxWidth,
    this.align = TextAlign.center,
    super.key,
  });

  final String text;
  final TextStyle style;
  final double? maxWidth;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = maxWidth ?? constraints.maxWidth;
        // A zero or unbounded width is a first frame or a collapsed parent.
        // Laying text out at width 0 throws and leaves the control blank.
        if (!maxW.isFinite || maxW <= 0) return const SizedBox.shrink();
        final scaler = MediaQuery.textScalerOf(context);
        return Text(
          text,
          textAlign: align,
          maxLines: 1,
          style: hairlineFitStyle(text, style, maxW, scaler),
        );
      },
    );
  }
}

/// At most two lines, sentence-aware (`Kit.wrapped`). Fixed pages.
class HairlineWrappedText extends StatelessWidget {
  const HairlineWrappedText(
    this.text, {
    required this.style,
    this.maxWidth,
    this.align = TextAlign.center,
    super.key,
  });

  final String text;
  final TextStyle style;
  final double? maxWidth;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = maxWidth ?? constraints.maxWidth;
        final scaler = MediaQuery.textScalerOf(context);
        final wrap = hairlineWrapTwo(text, style, maxW, scaler);
        if (wrap.second == null) {
          return Text(
            wrap.first,
            textAlign: align,
            maxLines: 1,
            style: hairlineFitStyle(wrap.first, style, maxW, scaler),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(wrap.first, textAlign: align, style: style, maxLines: 1),
            Text(
              wrap.second!,
              textAlign: align,
              maxLines: 1,
              style: hairlineFitStyle(wrap.second!, style, maxW, scaler),
            ),
          ],
        );
      },
    );
  }
}

/// Row label and optional second line (`Kit.rowText`).
class HairlineRowText extends StatelessWidget {
  const HairlineRowText({
    required this.label,
    this.sub,
    this.subAccent = false,
    this.maxWidth,
    super.key,
  });

  final String label;
  final String? sub;
  final bool subAccent;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final labelSize = context.hairlineSp(HairlineTokens.label);
    final subSize = context.hairlineSp(HairlineTokens.sub);
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = HairlineType.label.copyWith(
      fontSize: labelSize,
      color: p.fg,
    );
    final subStyle = HairlineType.sub.copyWith(
      fontSize: subSize,
      color: subAccent ? p.accentText : p.dim,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = maxWidth ?? constraints.maxWidth;
        Widget lines(String text, TextStyle style) {
          final broken = hairlineParagraph(text, style, w, scaler);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in broken)
                Text(
                  line,
                  style: hairlineFitStyle(line, style, w, scaler),
                  maxLines: 1,
                ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            lines(label, labelStyle),
            if (sub != null) ...[
              const SizedBox(height: HairlineTokens.subGap),
              lines(sub!, subStyle),
            ],
          ],
        );
      },
    );
  }
}

/// Height of row text for [label] and optional [sub] in [maxW].
double hairlineRowTextHeight(
  BuildContext context, {
  required String label,
  required String? sub,
  required double maxW,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final labelSize = context.hairlineSp(HairlineTokens.label);
  final subSize = context.hairlineSp(HairlineTokens.sub);
  final labelStyle = HairlineType.label.copyWith(fontSize: labelSize);
  final n = hairlineParagraph(label, labelStyle, maxW, scaler).length;
  var h = n * labelSize * HairlineTokens.labelLineHeight;
  if (sub == null) return h;
  final subStyle = HairlineType.sub.copyWith(fontSize: subSize);
  final m = hairlineParagraph(sub, subStyle, maxW, scaler).length;
  return h + HairlineTokens.subGap + m * subSize * HairlineTokens.subLineHeight;
}
