import 'package:chain_reaction/core/theme/app_theme.dart';

/// Store product ID of the "buy me a coffee" tip (a consumable).
const String kCoffeeProductId = 'support_coffee';

/// Store product IDs of the premium theme packs, from [AppThemes.all].
final Set<String> kThemeProductIds = {
  for (final theme in AppThemes.all) ?theme.productId,
};

/// Every product the shop sells.
final Set<String> kAllProductIds = {...kThemeProductIds, kCoffeeProductId};

/// The theme unlocked by [productId], or null for other products.
AppTheme? themeForProductId(String productId) =>
    AppThemes.all.where((theme) => theme.productId == productId).firstOrNull;
