class AppDimensions {
  // Design system: flat colour, hairlines, one accent, circles and pills,
  // one centred column (see architecture.md "Design system").

  /// The reading column (settings, shop, info) is at most this wide.
  static const double column = 560;

  /// Rules between rows and outlines of containers.
  static const double hairline = 1;

  /// Outline of something you press (outlined pills, the off switch).
  static const double pressOutline = 1.5;

  /// Height of a pill or segmented control in a list; main-page pills use
  /// [pillButtonHeight].
  static const double controlHeight = 48;

  /// Switch track and thumb.
  static const double switchWidth = 52;
  static const double switchHeight = 32;
  static const double switchThumb = 22;

  /// Gap between a target's shape and its focus ring.
  static const double focusGap = 2;

  /// Opacity of the foreground wash over a pressed target.
  static const double pressOpacity = 0.08;

  /// A theme swatch's diameter.
  static const double swatchSize = 44;

  /// Height of a secondary page's header.
  static const double headerHeight = 64;

  /// A control's approach to its new value (switch thumb, segmented
  /// highlight): exponential, no overshoot.
  static const int controlMotionMs = 220;

  /// Pages cross-fade.
  static const int pageMotionMs = 280;

  /// Theme changes cross-fade every colour.
  static const int themeMotionMs = 400;

  // Padding & Margins
  static const double paddingXS = 4;
  static const double paddingS = 8;
  static const double paddingSM = 12;
  static const double paddingM = 16;
  static const double paddingL = 24;
  static const double paddingXL = 32;

  // Border Radius
  static const double radiusS = 12;

  // Icon Sizes
  static const double iconS = 16;

  // Font Sizes
  static const double fontGiant = 40;

  // Specific Elements
  static const double pillButtonHeight = 56;

  // Orb/Grid
  static const double orbSizeSmall = 20; // Atom circle
  static const double atomReferenceCellSize = 60; // Cell size orbs are drawn at
  static const double orbOutlineWidth = 1;
  static const double orbOutlineOpacity = 0.6;

  // Game Grid Configurations
  static const double gridPadding = 16;

  // Grid Sizes: (rows, cols)
  static const Map<String, (int, int)> gridSizes = {
    'x_small': (6, 4),
    'small': (8, 5),
    'medium': (10, 6),
    'large': (12, 7),
    'x_large': (14, 8),
  };

  // Animation durations (ms)
  static const int flightDurationMs = 250;

  // UI Components
  static const double playerIndicatorSize = 16;

  // Atom Rendering
  static const double atomVibrationAmplitude = 0.8;
  static const double atomVibrationFrequency = 100;
  static const double atomBreathingScaleBy = 0.15;
  static const double atomSpacing2 = 6;
  // Triangle Layout (Count 3): an equilateral triangle around the cell centre
  // whose sides (17.3) match the two-orb spacing (17), so clusters read as
  // distinct orbs that just touch.
  static const double atomTriangleTopY = 10;
  static const double atomTriangleBottomX = 8.66;
  static const double atomTriangleBottomY = 5;

  // Grid & Cell
  static const double cellHighlightOpacity = 0.1;
  static const double cellHoverOpacity = 0.08;
  static const int cellAnimationDurationMs = 300;
  static const int masterAnimationDurationSec = 4;

  // Buttons
  static const double minTapTarget = 48;
  static const double focusRingWidth = 2;
}
