/// Core constants and configuration.
library;

export 'app_dimensions.dart';

class AppConstants {
  static const String developerUrl = 'https://saatvik.xyz';
  static const String buyMeACoffeeUrl = 'https://buymeacoffee.com/saatvik333';
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://saatvik.xyz/privacy',
  );
}
