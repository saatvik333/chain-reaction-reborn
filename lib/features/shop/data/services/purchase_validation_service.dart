import 'package:in_app_purchase/in_app_purchase.dart';

/// Validates purchases with on-device integrity checks only.
///
/// There is no server-side receipt verification: a rooted device can forge
/// entitlements. Add a backend before relying on this for anything valuable.
class PurchaseValidationService {
  const PurchaseValidationService();

  /// Whether [purchase] carries the store data needed to grant it.
  Future<bool> validate(PurchaseDetails purchase) async {
    final data = purchase.verificationData;
    return data.localVerificationData.isNotEmpty &&
        data.serverVerificationData.isNotEmpty;
  }
}
