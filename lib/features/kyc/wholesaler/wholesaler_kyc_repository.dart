import 'package:flutter/foundation.dart';

import '../shared/theme/kyc_theme.dart';

/// Shared KYC status for the wholesaler actor, mirroring
/// `FarmerKYCRepository` / `BuyerKYCRepository`. Wholesaler KYC surfaces
/// update this singleton whenever their displayed status changes, so
/// other screens (e.g. the community feed gate in
/// `MainNavigationScreen`) can read the same verified state.
class WholesalerKYCRepository extends ChangeNotifier {
  static final WholesalerKYCRepository _instance =
      WholesalerKYCRepository._internal();
  factory WholesalerKYCRepository() => _instance;
  WholesalerKYCRepository._internal();

  KYCVerificationStatus _status = KYCVerificationStatus.unverified;

  KYCVerificationStatus get status => _status;

  void updateStatus(KYCVerificationStatus newStatus) {
    if (_status != newStatus) {
      _status = newStatus;
      notifyListeners();
    }
  }
}
