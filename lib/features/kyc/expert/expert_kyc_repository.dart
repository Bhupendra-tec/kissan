import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/kyc_repository.dart';

/// Shared KYC status for the expert/vet actor, mirroring
/// `FarmerKYCRepository` / `BuyerKYCRepository`. The expert dashboard
/// updates this singleton whenever its displayed status changes, so
/// other screens (e.g. the community feed gate in
/// `MainNavigationScreen`) can read the same verified state.
class ExpertKYCRepository extends ChangeNotifier {
  static final ExpertKYCRepository _instance = ExpertKYCRepository._internal();
  factory ExpertKYCRepository() => _instance;
  ExpertKYCRepository._internal();

  final KycRepository _kycRepository = KycRepository();
  KYCVerificationStatus _status = KYCVerificationStatus.unverified;

  KYCVerificationStatus get status => _status;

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
}
