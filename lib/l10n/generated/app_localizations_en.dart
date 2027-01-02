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
  String get appearanceSubtitle => 'System, light, or dark';

  @override
  String get feelLabel => 'Feel';

  @override
  String get feelSubtitle => 'Haptics and how orbs move';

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
  String get resetSettingsSubtitle => 'Appearance, feel, and player names';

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
  String get themeSettingSubtitle => 'Colours for the board and the interface';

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
  String get playerNamesLabel => 'Player names';

  @override
  String get playerNamesSubtitle => 'Tap a name to edit it';

  @override
  String editPlayerTitle(int index) {
    return 'Edit player $index';
  }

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
  String get coffeeSupport => 'Optional support for Saatvik';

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
  String get buyCoffee => 'Buy Me a Coffee';

  @override
  String get openLabel => 'Open';

  @override
  String themeLabel(Object themeName) {
    return '$themeName theme';
  }

  @override
  String get routeErrorTitle => 'Page not found';

  @override
  String get routeErrorMessage =>
      'This page doesn\'t exist or can no longer be opened.';
}
