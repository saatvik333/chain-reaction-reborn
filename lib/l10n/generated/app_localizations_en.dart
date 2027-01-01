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
  String get playersLabel => 'Players';

  @override
  String get gridSizeLabel => 'Grid size';

  @override
  String get startGame => 'Start game';

  @override
  String get gridSizeXSmall => 'Extra small';

  @override
  String get gridSizeSmall => 'Small';

  @override
  String get gridSizeMedium => 'Medium';

  @override
  String get gridSizeLarge => 'Large';

  @override
  String get gridSizeXLarge => 'Extra large';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get newGame => 'New game';

  @override
  String get exitGame => 'Exit game';

  @override
  String get winner => 'Winner';

  @override
  String get playAgain => 'Play again';

  @override
  String get mainMenu => 'Main menu';

  @override
  String get totalMoves => 'Total moves';

  @override
  String get duration => 'Duration';

  @override
  String get territory => 'Territory';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get themeModeTitle => 'Appearance';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get hapticFeedback => 'Haptic feedback';

  @override
  String get hapticFeedbackSubtitle => 'Vibrate when orbs are placed or burst';

  @override
  String get resetSettings => 'Reset settings';

  @override
  String get resetSettingsConfirm => 'Reset';

  @override
  String get settingsResetDone => 'Settings reset';

  @override
  String get resetSettingsQuestion =>
      'Reset appearance, haptic feedback, orb animations, cell highlight and player names? Your color theme is kept.';

  @override
  String get keepSettings => 'Keep';

  @override
  String get themeSettingLabel => 'Theme';

  @override
  String get orbSpin => 'Orb spin';

  @override
  String get orbSpinSubtitle => 'Orbs slowly turn inside their cell';

  @override
  String get orbShake => 'Orb shake';

  @override
  String get orbShakeSubtitle => 'Orbs that are about to burst tremble';

  @override
  String get orbPulse => 'Orb pulse';

  @override
  String get orbPulseSubtitle => 'Orbs gently grow and shrink';

  @override
  String get cellHighlight => 'Cell highlight';

  @override
  String get cellHighlightSubtitle => 'Tint cells that hold orbs';

  @override
  String editPlayerTitle(int index) {
    return 'Edit player $index';
  }

  @override
  String get shopTitle => 'Shop';

  @override
  String get restorePurchasesText =>
      'Bought theme packs before, or on another device? Restore them here.';

  @override
  String get restorePurchasesButton => 'Restore purchases';

  @override
  String get infoTitle => 'Info';

  @override
  String get howToPlayHeader => 'How to play';

  @override
  String get versionLabel => 'Version';

  @override
  String get developerLabel => 'Developer';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactLabel => 'Contact';

  @override
  String get linkOpenFailed => 'Couldn\'t open it. Copied to the clipboard.';

  @override
  String get htpBullet1 =>
      'Take turns placing an orb in an empty cell or one you already own. When a cell reaches critical mass, it bursts and sends one orb to each neighboring cell.';

  @override
  String get htpBullet2 =>
      'Bursts can set off chain reactions. Every cell an orb lands in becomes yours, along with all the orbs in it.';

  @override
  String get htpBullet3 =>
      'Critical mass: corner 2, edge 3, center 4. Once everyone has moved, a player with no orbs left is out. The last player with orbs on the board wins.';

  @override
  String get developerName => 'saatvik333';

  @override
  String get supportEmail => 'saatvik333sharma@gmail.com';

  @override
  String get aboutLabel => 'About';

  @override
  String get viewLabel => 'View';

  @override
  String get toggleFullscreen => 'Toggle Fullscreen';

  @override
  String get appLegalese => '© 2026 Saatvik Sharma. Licensed under GPLv3.';

  @override
  String get computerThinking => 'Computer is thinking…';

  @override
  String playerTurn(String name) {
    return '$name\'s turn';
  }

  @override
  String defaultPlayerName(int index) {
    return 'Player $index';
  }

  @override
  String get pauseGame => 'Pause game';

  @override
  String get undoMove => 'Undo move';

  @override
  String get newGameQuestion => 'Discard this game and start over?';

  @override
  String get keepPlaying => 'Keep playing';

  @override
  String get startOver => 'Start over';

  @override
  String get gameModeLabel => 'Game mode';

  @override
  String get localMultiplayer => 'With friends';

  @override
  String get vsComputer => 'Vs computer';

  @override
  String get next => 'Next';

  @override
  String get continueGame => 'Continue game';

  @override
  String get difficultyLabel => 'Difficulty';

  @override
  String get computerPlayer => 'Computer';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyExtreme => 'Extreme';

  @override
  String get difficultyGod => 'God';

  @override
  String get previousPlayerCount => 'Previous player count';

  @override
  String get nextPlayerCount => 'Next player count';

  @override
  String get previousDifficulty => 'Previous difficulty';

  @override
  String get nextDifficulty => 'Next difficulty';

  @override
  String get previousGridSize => 'Previous grid size';

  @override
  String get nextGridSize => 'Next grid size';

  @override
  String savedGameSummaryLocal(int playerCount, String gridSize) {
    String _temp0 = intl.Intl.pluralLogic(
      playerCount,
      locale: localeName,
      other: '$playerCount players',
      one: '1 player',
    );
    return '$_temp0 · $gridSize grid';
  }

  @override
  String savedGameSummaryComputer(
    String mode,
    String difficulty,
    String gridSize,
  ) {
    return '$mode · $difficulty · $gridSize grid';
  }

  @override
  String get versionUnknown => 'Unknown';

  @override
  String get linkCopiedToClipboard =>
      'Couldn\'t open the link. Copied it to the clipboard instead.';

  @override
  String get gameBoardLabel => 'Game board';

  @override
  String get gameBoardHint => 'Select a cell to place an orb';

  @override
  String cellEmpty(int row, int column) {
    return 'Row $row, column $column, empty';
  }

  @override
  String cellOwned(int row, int column, String owner, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orbs',
      one: '1 orb',
    );
    return 'Row $row, column $column, $owner, $_temp0';
  }

  @override
  String get editPlayerNameHint => 'Edit name';

  @override
  String get ownedLabel => 'Owned';

  @override
  String get buyCoffee => 'Buy me a coffee';

  @override
  String get supportDeveloper => 'A one-off tip to support development';

  @override
  String get openLabel => 'Open';

  @override
  String get restoringPurchases => 'Restoring…';

  @override
  String lockedThemeLabel(Object themeName) {
    return '$themeName, locked theme';
  }

  @override
  String themeLabel(Object themeName) {
    return '$themeName theme';
  }

  @override
  String themePackTitle(Object themeName) {
    return '$themeName theme pack';
  }

  @override
  String get buy => 'Buy';

  @override
  String get purchasesUnsupported =>
      'Purchases are available in the Android app.';

  @override
  String get shopLoading => 'Loading…';

  @override
  String get shopLoadFailed =>
      'Couldn\'t load the shop. Check your connection and try again.';

  @override
  String get shopRetry => 'Retry';

  @override
  String get shopItemLoadFailed => 'Couldn\'t load';

  @override
  String get themePackLocked => 'Locked';

  @override
  String get themeInUse => 'In use';

  @override
  String get useTheme => 'Use';

  @override
  String get restoreButton => 'Restore';

  @override
  String get productUnavailableLabel => 'Unavailable';

  @override
  String get purchasingLabel => 'Purchasing…';

  @override
  String get purchasePendingLabel => 'Pending';

  @override
  String themeUnlocked(Object themeName) {
    return '$themeName theme pack unlocked';
  }

  @override
  String get coffeeThanks => 'Thanks for the coffee!';

  @override
  String get purchasePending =>
      'Payment pending. Your purchase unlocks once the payment clears.';

  @override
  String get purchaseCancelled => 'Purchase cancelled';

  @override
  String get purchaseFailedAlreadyOwned =>
      'You already own this. Restoring your purchases…';

  @override
  String get purchaseFailedNetwork =>
      'Couldn\'t reach the store. Check your connection and try again.';

  @override
  String get purchaseFailedStoreUnavailable =>
      'The store isn\'t available on this device.';

  @override
  String get purchaseFailedProductUnavailable =>
      'This item isn\'t available right now.';

  @override
  String get purchaseFailedVerification =>
      'This purchase couldn\'t be verified, so it wasn\'t completed.';

  @override
  String get purchaseFailedNotSaved =>
      'Couldn\'t save this purchase on your device. It will be restored the next time you open the app.';

  @override
  String get purchaseFailedNotStarted => 'Couldn\'t open the store. Try again.';

  @override
  String get purchaseFailedUnknown =>
      'The purchase didn\'t go through. Try again.';

  @override
  String restoreCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count theme packs',
      one: 'Restored 1 theme pack',
      zero: 'Nothing to restore',
    );
    return '$_temp0';
  }

  @override
  String get restoreFailed =>
      'Couldn\'t restore purchases. Check your connection and try again.';

  @override
  String get routeErrorTitle => 'Page not found';

  @override
  String get routeErrorMessage =>
      'This page doesn\'t exist or can no longer be opened.';
}
