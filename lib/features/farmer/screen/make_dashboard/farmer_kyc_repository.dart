import 'package:flutter/foundation.dart';
import '../../../kyc/services/kyc_repository.dart';
import '../../../kyc/shared/theme/kyc_theme.dart';

class FarmerKYCRepository extends ChangeNotifier {
  static final FarmerKYCRepository _instance = FarmerKYCRepository._internal();
  factory FarmerKYCRepository() => _instance;
  FarmerKYCRepository._internal();

  final KycRepository _kycRepository = KycRepository();
  KYCVerificationStatus _status = KYCVerificationStatus.unverified;
  bool _hasShownInitialPopup = false;

  KYCVerificationStatus get status => _status;
  bool get hasShownInitialPopup => _hasShownInitialPopup;

  Future<void> initialize(String userId) async {
    _status = await _kycRepository.fetchKycStatus(userId);
    notifyListeners();
  }

  void updateStatus(KYCVerificationStatus newStatus) {
    if (_status != newStatus) {
      _status = newStatus;
      notifyListeners();
    }
  }

  void markPopupShown() {
    _hasShownInitialPopup = true;
  }
}
