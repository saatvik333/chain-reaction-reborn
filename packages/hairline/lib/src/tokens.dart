/// Sizes and type scale from `Kit` and `DESIGN.md`. Lengths are logical pixels
/// (dp); type sizes are logical pixels at font scale 1 (sp).
abstract final class HairlineTokens {
  static const double title = 16;
  static const double label = 16;
  static const double sub = 13;
  static const double control = 14;

  /// Caption above a value (`DESIGN.md`). 12 sp. Java `Kit` never named this.
  static const double caption = 12;
  static const double CAPTION = caption;
  static const double captionFloor = 10;
  static const double captionLineHeight = 1.3;

  /// In-game HUD value. Smaller than the page instrument so the board stays
  /// the main surface.
  static const double valueHud = 28;

  /// Page instrument value: pause and the winner name.
  static const double valuePage = 40;

  /// Winner colour mark under the name.
  static const double mark = 72;

  /// Reserved board height while the grid has no cells yet.
  static const double boardSlot = 240;

  static const double pad = 16;

  /// Half of [pad]. Tight gaps between related controls.
  static const double gap = 8;
  static const double controlH = 40;
  static const double touch = 48;
  static const double column = 480;
  static const double columnMargin = 24;
  static const double switchW = 48;
  static const double switchH = 28;
  static const double focusW = 2;
  static const double focusGap = 3;
  static const double maxFontScale = 1.3;
  static const int maxLines = 6;

  static const double hairline = 1;
  static const double pressOutline = 1.25;
  static const double outlinedPillStroke = 1;
  static const double outlinedPillDimAlpha = 0.7;
  static const double pressWash = 0.08;

  /// Wash on a filled accent control, light enough to read on the black pill.
  static const double pressWashOnAccent = 0.22;

  /// Gap between a control edge and its tap wash, matching the stepper
  /// press circle (`rr - 3 dp`). Circle and arrow highlights keep this.
  static const double pressInset = 4;

  /// Pill-toggle wash inset. Smaller than [pressInset] so the highlight
  /// sits close to the selected pill. Arrow highlights keep [pressInset].
  static const double segmentPressInset = 2;
  static const double headerChevron = 6;
  static const double headerStroke = 1.5;
  static const double stepperChevron = 5;
  static const double stepperChevronStroke = 1.5;
  static const double iconStroke = 1.5;
  static const double iconStrokeWide = 1.75;
  static const double iconDisc = 16;
  static const double headerCentreBelowInset = 32;
  static const double settingsListBelowInset = 64;
  static const double settingsListStart = 8;
  static const double settingsListEnd = 24;
  static const double labelControlGap = 12;
  static const double swatchAbove = 14;
  static const double swatchMax = 40;
  static const double swatchGapMin = 8;
  static const double swatchGapMax = 16;
  static const double bottomBarAboveInset = 40;
  static const double topBar = 56;
  static const double dockGap = 16;
  static const double sheetRadius = 20;
  static const double sheetScrim = 0.42;
  static const double pillMinWidth = 112;
  static const double pillMinWidthFloor = 72;
  static const double pillHorizontalPad = 24;
  static const double scrollThumb = 2;
  static const double scrollThumbMin = 24;
  static const double radioRadius = 10;
  static const double radioStroke = 1.5;
  static const double segmentInset = 3;
  static const double minSegmentFit = 0.9;
  static const double stackedOptionExtra = 16;
  static const double stackedOptionLine = 1.3;
  static const double labelLineHeight = 1.3;
  static const double subLineHeight = 1.4;
  static const double subGap = 2;
  static const double pageRise = 24;
  static const double pageDrift = 16;
  static const double backPreview = 0.3;
  static const double arrivalPulse = 0.7;
  static const double instrumentHighlightTau = 0.07;
  static const int stepperRepeatDelayMs = 450;
  static const int stepperRepeatMs = 70;
  static const int liveRegionGapMs = 1500;
}
