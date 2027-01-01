import 'package:flutter/painting.dart';

import 'tokens.dart';

/// Rubik roles. Light (300) for the one large instrument value; Regular (400)
/// for everything else. Sizes match `Kit` and `DESIGN.md`.
abstract final class HairlineType {
  static const String family = 'Rubik';
  static const String package = 'hairline';

  static const TextStyle title = TextStyle(
    fontFamily: family,
    package: package,
    fontSize: HairlineTokens.title,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  static const TextStyle label = TextStyle(
    fontFamily: family,
    package: package,
    fontSize: HairlineTokens.label,
    fontWeight: FontWeight.w400,
    height: HairlineTokens.labelLineHeight,
  );

  static const TextStyle sub = TextStyle(
    fontFamily: family,
    package: package,
    fontSize: HairlineTokens.sub,
    fontWeight: FontWeight.w400,
    height: HairlineTokens.subLineHeight,
  );

  static const TextStyle control = TextStyle(
    fontFamily: family,
    package: package,
    fontSize: HairlineTokens.control,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );

  /// Caption, 12 sp. Line height matches [HairlineTokens.captionLineHeight].
  static const TextStyle caption = TextStyle(
    fontFamily: family,
    package: package,
    fontSize: HairlineTokens.CAPTION,
    fontWeight: FontWeight.w400,
    height: HairlineTokens.captionLineHeight,
  );

  /// The one large value an instrument shows.
  static TextStyle value(double size) => TextStyle(
    fontFamily: family,
    package: package,
    fontSize: size,
    fontWeight: FontWeight.w300,
    height: 1.15,
  );
}
