/// Core constants and configuration.
library;

export 'app_dimensions.dart';

class AppConstants {
  /// Public site for this app. Privacy and contact open these pages.
  /// Developer is Saatvik's own site. Coffee stays on the original Buy Me a
  /// Coffee URL.
  static const String siteUrl = 'https://crr.saatvik.me';
  static const String developerUrl = 'https://saatvik.me';
  static const String contactUrl = '$siteUrl/contact';
  static const String buyMeACoffeeUrl = 'https://buymeacoffee.com/saatvik333';
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '$siteUrl/privacy',
  );
}
