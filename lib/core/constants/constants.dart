/// Core constants and configuration.
library;

export 'app_dimensions.dart';

class AppConstants {
  /// Public site for this app. Info opens these pages; the game stays free.
  static const String siteUrl = 'https://chainreactioncrr.sattvic.me';
  static const String developerUrl = siteUrl;
  static const String contactUrl = '$siteUrl/contact';
  static const String buyMeACoffeeUrl = '$siteUrl/coffee';
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '$siteUrl/privacy',
  );
}
