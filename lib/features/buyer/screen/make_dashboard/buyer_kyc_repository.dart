import 'package:flutter/foundation.dart';

enum KYCVerificationStatus {
  unverified,
  submitted,
  verified,
}

class BuyerKYCRepository extends ChangeNotifier {
  static final BuyerKYCRepository _instance = BuyerKYCRepository._internal();
  factory BuyerKYCRepository() => _instance;
  BuyerKYCRepository._internal();

  KYCVerificationStatus _status = KYCVerificationStatus.unverified;
  bool _hasShownInitialPopup = false;

  KYCVerificationStatus get status => _status;
  bool get hasShownInitialPopup => _hasShownInitialPopup;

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
