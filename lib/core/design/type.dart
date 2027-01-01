import 'package:flutter/painting.dart';

/// Text roles. The platform font (no download, so text never reflows after
/// first paint), two weights: Light for the one large value a page shows,
/// Regular for everything else. Hierarchy comes from size, never weight.
abstract final class AppType {
  /// A secondary page's title.
  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  /// A row's label.
  static const TextStyle label = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  /// A row's second line, and short supporting text.
  static const TextStyle sub = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Text in pills and segments.
  static const TextStyle control = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0.2,
  );

  /// The small spaced capitals above a value ("PLAYERS"). The words are
  /// stored in sentence case; [caps] upper-cases them for display.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
    letterSpacing: 1.6,
  );

  /// Paragraphs (how to play).
  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.55,
  );

  /// The one large value a page shows, in Light, with tabular figures so
  /// changing numbers never shift.
  static TextStyle value(double size) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w300,
    height: 1.15,
    fontFeatures: tabular,
  );

  /// Figures that line up and keep their width as they change.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// [text] as a caption: upper-cased for display.
  static String caps(String text) => text.toUpperCase();
}
