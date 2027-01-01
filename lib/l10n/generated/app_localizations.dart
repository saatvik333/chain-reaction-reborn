import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Chain Reaction Reborn'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @playersLabel.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get playersLabel;

  /// No description provided for @gridSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grid size'**
  String get gridSizeLabel;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @gridSizeXSmall.
  ///
  /// In en, this message translates to:
  /// **'Extra small'**
  String get gridSizeXSmall;

  /// No description provided for @gridSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get gridSizeSmall;

  /// No description provided for @gridSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get gridSizeMedium;

  /// No description provided for @gridSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get gridSizeLarge;

  /// No description provided for @gridSizeXLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get gridSizeXLarge;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @exitGame.
  ///
  /// In en, this message translates to:
  /// **'Exit game'**
  String get exitGame;

  /// No description provided for @winner.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winner;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenu;

  /// No description provided for @totalMoves.
  ///
  /// In en, this message translates to:
  /// **'Total moves'**
  String get totalMoves;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @territory.
  ///
  /// In en, this message translates to:
  /// **'Territory'**
  String get territory;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @themeModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeModeTitle;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vibrate when orbs are placed or burst'**
  String get hapticFeedbackSubtitle;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetSettingsConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Settings reset'**
  String get settingsResetDone;

  /// No description provided for @resetSettingsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reset appearance, haptic feedback, orb animations, cell highlight and player names? Your color theme is kept.'**
  String get resetSettingsQuestion;

  /// No description provided for @keepSettings.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepSettings;

  /// No description provided for @themeSettingLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeSettingLabel;

  /// No description provided for @orbSpin.
  ///
  /// In en, this message translates to:
  /// **'Orb spin'**
  String get orbSpin;

  /// No description provided for @orbSpinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Orbs slowly turn inside their cell'**
  String get orbSpinSubtitle;

  /// No description provided for @orbShake.
  ///
  /// In en, this message translates to:
  /// **'Orb shake'**
  String get orbShake;

  /// No description provided for @orbShakeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Orbs that are about to burst tremble'**
  String get orbShakeSubtitle;

  /// No description provided for @orbPulse.
  ///
  /// In en, this message translates to:
  /// **'Orb pulse'**
  String get orbPulse;

  /// No description provided for @orbPulseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Orbs gently grow and shrink'**
  String get orbPulseSubtitle;

  /// No description provided for @cellHighlight.
  ///
  /// In en, this message translates to:
  /// **'Cell highlight'**
  String get cellHighlight;

  /// No description provided for @cellHighlightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tint cells that hold orbs'**
  String get cellHighlightSubtitle;

  /// No description provided for @editPlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit player {index}'**
  String editPlayerTitle(int index);

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// No description provided for @restorePurchasesText.
  ///
  /// In en, this message translates to:
  /// **'Bought theme packs before, or on another device? Restore them here.'**
  String get restorePurchasesText;

  /// No description provided for @restorePurchasesButton.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchasesButton;

  /// No description provided for @infoTitle.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get infoTitle;

  /// No description provided for @howToPlayHeader.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlayHeader;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @developerLabel.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developerLabel;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contactLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactLabel;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open it. Copied to the clipboard.'**
  String get linkOpenFailed;

  /// No description provided for @htpBullet1.
  ///
  /// In en, this message translates to:
  /// **'Take turns placing an orb in an empty cell or one you already own. When a cell reaches critical mass, it bursts and sends one orb to each neighboring cell.'**
  String get htpBullet1;

  /// No description provided for @htpBullet2.
  ///
  /// In en, this message translates to:
  /// **'Bursts can set off chain reactions. Every cell an orb lands in becomes yours, along with all the orbs in it.'**
  String get htpBullet2;

  /// No description provided for @htpBullet3.
  ///
  /// In en, this message translates to:
  /// **'Critical mass: corner 2, edge 3, center 4. Once everyone has moved, a player with no orbs left is out. The last player with orbs on the board wins.'**
  String get htpBullet3;

  /// No description provided for @developerName.
  ///
  /// In en, this message translates to:
  /// **'saatvik333'**
  String get developerName;

  /// No description provided for @supportEmail.
  ///
  /// In en, this message translates to:
  /// **'saatvik333sharma@gmail.com'**
  String get supportEmail;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @viewLabel.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewLabel;

  /// No description provided for @toggleFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Toggle Fullscreen'**
  String get toggleFullscreen;

  /// No description provided for @appLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Saatvik Sharma. Licensed under GPLv3.'**
  String get appLegalese;

  /// No description provided for @computerThinking.
  ///
  /// In en, this message translates to:
  /// **'Computer is thinking…'**
  String get computerThinking;

  /// Announced to screen readers when it becomes this player's turn.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn'**
  String playerTurn(String name);

  /// Name of a player who has not set a custom name.
  ///
  /// In en, this message translates to:
  /// **'Player {index}'**
  String defaultPlayerName(int index);

  /// No description provided for @pauseGame.
  ///
  /// In en, this message translates to:
  /// **'Pause game'**
  String get pauseGame;

  /// No description provided for @undoMove.
  ///
  /// In en, this message translates to:
  /// **'Undo move'**
  String get undoMove;

  /// No description provided for @newGameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Discard this game and start over?'**
  String get newGameQuestion;

  /// No description provided for @keepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlaying;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @gameModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Game mode'**
  String get gameModeLabel;

  /// No description provided for @localMultiplayer.
  ///
  /// In en, this message translates to:
  /// **'With friends'**
  String get localMultiplayer;

  /// No description provided for @vsComputer.
  ///
  /// In en, this message translates to:
  /// **'Vs computer'**
  String get vsComputer;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue game'**
  String get continueGame;

  /// No description provided for @difficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficultyLabel;

  /// No description provided for @computerPlayer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computerPlayer;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyExtreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get difficultyExtreme;

  /// No description provided for @difficultyGod.
  ///
  /// In en, this message translates to:
  /// **'God'**
  String get difficultyGod;

  /// No description provided for @previousPlayerCount.
  ///
  /// In en, this message translates to:
  /// **'Previous player count'**
  String get previousPlayerCount;

  /// No description provided for @nextPlayerCount.
  ///
  /// In en, this message translates to:
  /// **'Next player count'**
  String get nextPlayerCount;

  /// No description provided for @previousDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Previous difficulty'**
  String get previousDifficulty;

  /// No description provided for @nextDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Next difficulty'**
  String get nextDifficulty;

  /// No description provided for @previousGridSize.
  ///
  /// In en, this message translates to:
  /// **'Previous grid size'**
  String get previousGridSize;

  /// No description provided for @nextGridSize.
  ///
  /// In en, this message translates to:
  /// **'Next grid size'**
  String get nextGridSize;

  /// Summary of the saved game shown under the Continue game button for a local multiplayer game.
  ///
  /// In en, this message translates to:
  /// **'{playerCount, plural, =1{1 player} other{{playerCount} players}} · {gridSize} grid'**
  String savedGameSummaryLocal(int playerCount, String gridSize);

  /// Summary of the saved game shown under the Continue game button for a game against the computer.
  ///
  /// In en, this message translates to:
  /// **'{mode} · {difficulty} · {gridSize} grid'**
  String savedGameSummaryComputer(
    String mode,
    String difficulty,
    String gridSize,
  );

  /// No description provided for @versionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get versionUnknown;

  /// No description provided for @linkCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link. Copied it to the clipboard instead.'**
  String get linkCopiedToClipboard;

  /// No description provided for @gameBoardLabel.
  ///
  /// In en, this message translates to:
  /// **'Game board'**
  String get gameBoardLabel;

  /// No description provided for @gameBoardHint.
  ///
  /// In en, this message translates to:
  /// **'Select a cell to place an orb'**
  String get gameBoardHint;

  /// Accessibility label for an empty game board cell.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}, empty'**
  String cellEmpty(int row, int column);

  /// Accessibility label for a game board cell holding orbs of the player named owner.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}, {owner}, {count, plural, =1{1 orb} other{{count} orbs}}'**
  String cellOwned(int row, int column, String owner, int count);

  /// No description provided for @editPlayerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editPlayerNameHint;

  /// No description provided for @ownedLabel.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get ownedLabel;

  /// No description provided for @buyCoffee.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get buyCoffee;

  /// No description provided for @supportDeveloper.
  ///
  /// In en, this message translates to:
  /// **'A one-off tip to support development'**
  String get supportDeveloper;

  /// No description provided for @openLabel.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLabel;

  /// No description provided for @restoringPurchases.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoringPurchases;

  /// No description provided for @lockedThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'{themeName}, locked theme'**
  String lockedThemeLabel(Object themeName);

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'{themeName} theme'**
  String themeLabel(Object themeName);

  /// No description provided for @themePackTitle.
  ///
  /// In en, this message translates to:
  /// **'{themeName} theme pack'**
  String themePackTitle(Object themeName);

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @purchasesUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Purchases are available in the Android app.'**
  String get purchasesUnsupported;

  /// No description provided for @shopLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get shopLoading;

  /// No description provided for @shopLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the shop. Check your connection and try again.'**
  String get shopLoadFailed;

  /// No description provided for @shopRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get shopRetry;

  /// No description provided for @shopItemLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get shopItemLoadFailed;

  /// No description provided for @themePackLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get themePackLocked;

  /// No description provided for @themeInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get themeInUse;

  /// No description provided for @useTheme.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useTheme;

  /// No description provided for @restoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreButton;

  /// No description provided for @productUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get productUnavailableLabel;

  /// No description provided for @purchasingLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchasing…'**
  String get purchasingLabel;

  /// No description provided for @purchasePendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get purchasePendingLabel;

  /// No description provided for @themeUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{themeName} theme pack unlocked'**
  String themeUnlocked(Object themeName);

  /// No description provided for @coffeeThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the coffee!'**
  String get coffeeThanks;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending. Your purchase unlocks once the payment clears.'**
  String get purchasePending;

  /// No description provided for @purchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled'**
  String get purchaseCancelled;

  /// No description provided for @purchaseFailedAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'You already own this. Restoring your purchases…'**
  String get purchaseFailedAlreadyOwned;

  /// No description provided for @purchaseFailedNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the store. Check your connection and try again.'**
  String get purchaseFailedNetwork;

  /// No description provided for @purchaseFailedStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store isn\'t available on this device.'**
  String get purchaseFailedStoreUnavailable;

  /// No description provided for @purchaseFailedProductUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This item isn\'t available right now.'**
  String get purchaseFailedProductUnavailable;

  /// No description provided for @purchaseFailedVerification.
  ///
  /// In en, this message translates to:
  /// **'This purchase couldn\'t be verified, so it wasn\'t completed.'**
  String get purchaseFailedVerification;

  /// No description provided for @purchaseFailedNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this purchase on your device. It will be restored the next time you open the app.'**
  String get purchaseFailedNotSaved;

  /// No description provided for @purchaseFailedNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the store. Try again.'**
  String get purchaseFailedNotStarted;

  /// No description provided for @purchaseFailedUnknown.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. Try again.'**
  String get purchaseFailedUnknown;

  /// Result of a restore the user asked for: how many theme packs the store confirmed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to restore} =1{Restored 1 theme pack} other{Restored {count} theme packs}}'**
  String restoreCompleted(int count);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore purchases. Check your connection and try again.'**
  String get restoreFailed;

  /// No description provided for @routeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routeErrorTitle;

  /// No description provided for @routeErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or can no longer be opened.'**
  String get routeErrorMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
