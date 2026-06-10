// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Chain Reaction Reborn';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get back => 'Back';

  @override
  String get playersLabel => 'PLAYERS';

  @override
  String get gridSizeLabel => 'GRID SIZE';

  @override
  String get orbsLabel => 'ORBS';

  @override
  String get startGame => 'Start Game';

  @override
  String get gridSizeXSmall => 'X Small';

  @override
  String get gridSizeSmall => 'Small';

  @override
  String get gridSizeMedium => 'Medium';

  @override
  String get gridSizeLarge => 'Large';

  @override
  String get gridSizeXLarge => 'X Large';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get newGame => 'New Game';

  @override
  String get exitGame => 'Exit Game';

  @override
  String get winner => 'Winner!';

  @override
  String get playAgain => 'Play Again';

  @override
  String get mainMenu => 'Main Menu';

  @override
  String get totalMoves => 'Total Moves';

  @override
  String get duration => 'Duration';

  @override
  String get territory => 'Territory';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get preferencesHeader => 'PREFERENCES';

  @override
  String get playerSettingsHeader => 'PLAYER SETTINGS';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get hapticFeedbackSubtitle => 'Vibration on touch';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get darkModeSubtitle => 'Switch between light and dark';

  @override
  String get resetSettings => 'Reset Settings';

  @override
  String get on => 'ON';

  @override
  String get off => 'OFF';

  @override
  String get atomRotation => 'Atom Rotation';

  @override
  String get atomRotationSubtitle => 'Spinning animation';

  @override
  String get atomVibration => 'Atom Vibration';

  @override
  String get atomVibrationSubtitle => 'Critical mass shake';

  @override
  String get atomBreathing => 'Atom Breathing';

  @override
  String get atomBreathingSubtitle => 'Pulse animation';

  @override
  String get cellHighlight => 'Cell Highlight';

  @override
  String get cellHighlightSubtitle => 'Tint occupied cells';

  @override
  String get editPlayerTitle => 'Edit Player';

  @override
  String get nameLabel => 'Name';

  @override
  String get themesTitle => 'Themes';

  @override
  String get availableThemesHeader => 'AVAILABLE THEMES';

  @override
  String get getMoreThemes => 'Get More Themes';

  @override
  String get shopTitle => 'Shop';

  @override
  String get removeAdsHeader => 'REMOVE ADS';

  @override
  String get themePacksHeader => 'THEME PACKS';

  @override
  String get purchasesHeader => 'PURCHASES';

  @override
  String get adFreeTitle => 'Ad-Free Experience';

  @override
  String get adFreeSubtitle => 'Play without interruptions';

  @override
  String get restorePurchasesText =>
      'Already bought items? Restore your previous purchases.';

  @override
  String get restorePurchasesButton => 'Restore Purchases';

  @override
  String get retroThemeTitle => 'Retro Theme';

  @override
  String get retroThemeSubtitle => '8-bit style graphics';

  @override
  String get neonThemeTitle => 'Neon Nights';

  @override
  String get neonThemeSubtitle => 'High contrast glow';

  @override
  String get pastelThemeTitle => 'Pastel Dream';

  @override
  String get pastelThemeSubtitle => 'Soft color palette';

  @override
  String get infoTitle => 'Info';

  @override
  String get howToPlayHeader => 'HOW TO PLAY';

  @override
  String get aboutHeader => 'ABOUT';

  @override
  String get supportHeader => 'SUPPORT';

  @override
  String get versionLabel => 'Version';

  @override
  String get developerLabel => 'Developer';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get contactMe => 'Contact Me';

  @override
  String get supportMessage =>
      'Experiencing issues or have a suggestion? I\'d love to hear from you.';

  @override
  String get htpBullet1 =>
      'Players take turns placing orbs in their cells. Once a cell reaches critical mass, it explodes into surrounding cells.';

  @override
  String get htpBullet2 =>
      'Explosions can cause chain reactions. Opponent cells captured by explosions change color to yours.';

  @override
  String get htpBullet3 =>
      'Critical Mass: Corner = 2, Edge = 3, Center = 4. The winner is the last player with orbs on the board.';

  @override
  String get developerName => 'saatvik333';

  @override
  String get supportEmail => 'saatvik333sharma@gmail.com';

  @override
  String get menuLabel => 'Chain Reaction';

  @override
  String get aboutLabel => 'About';

  @override
  String get viewLabel => 'View';

  @override
  String get toggleFullscreen => 'Toggle Fullscreen';

  @override
  String get appLegalese => '2026 Saatvik';

  @override
  String get computerThinking => 'Computer Thinking...';

  @override
  String get unknownGrid => 'Unknown';

  @override
  String get gameModeLabel => 'GAME MODE';

  @override
  String get localMultiplayer => 'Local Multiplayer';

  @override
  String get vsComputer => 'Vs Computer';

  @override
  String get next => 'Next';

  @override
  String get supportDevelopmentHeader => 'SUPPORT DEVELOPMENT';

  @override
  String get continueGame => 'Continue Game';

  @override
  String get noSavedGameFound => 'No saved game found.';

  @override
  String get difficultyLabel => 'DIFFICULTY';

  @override
  String get computerPlayer => 'Computer';

  @override
  String get backToModeSelection => 'Back to mode selection';

  @override
  String get gameBoardLabel => 'Game board';

  @override
  String get gameBoardHint => 'Select a cell to place an orb';

  @override
  String get emptyCellOwner => 'Empty';

  @override
  String get orb => 'orb';

  @override
  String get orbs => 'orbs';

  @override
  String get cellHint => 'Tap to place an orb';

  @override
  String cellSemanticLabel(
    int row,
    int column,
    Object owner,
    int atomCount,
    Object orbOrOrbs,
  ) {
    return 'Row $row, column $column, owned by $owner, $atomCount $orbOrOrbs';
  }

  @override
  String editPlayerName(Object index) {
    return 'Edit player $index name';
  }

  @override
  String get ownedLabel => 'Owned';

  @override
  String get currentlyOwned => 'Currently owned';

  @override
  String unlockTheme(Object themeName) {
    return 'Unlock $themeName';
  }

  @override
  String get buyCoffee => 'Buy Coffee';

  @override
  String get supportDeveloperExternal => 'Open support link';

  @override
  String get supportDeveloper => 'Support developer';

  @override
  String get openLabel => 'Open';

  @override
  String get supportLinkCopied => 'Support link copied';

  @override
  String visitSupportLink(Object link) {
    return 'Visit support link: $link';
  }

  @override
  String get restoringPurchases => 'Restoring purchases...';

  @override
  String lockedThemeLabel(Object themeName) {
    return '$themeName, locked theme';
  }

  @override
  String themeLabel(Object themeName) {
    return '$themeName theme';
  }

  @override
  String shopError(Object error) {
    return 'Shop error: $error';
  }

  @override
  String themePackTitle(Object themeName) {
    return '$themeName Theme';
  }

  @override
  String unlockThemeForPrice(Object price) {
    return 'Unlock this theme for $price';
  }

  @override
  String get buy => 'Buy';

  @override
  String routeError(Object error) {
    return 'Route error: $error';
  }
}
