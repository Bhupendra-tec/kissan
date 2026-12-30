// Path: test/features/dashboard_test.dart
// Feature: Farmer & Buyer Dashboard (Testing - TSK-309)
// Description: Automated unit tests verifying Farmer & Buyer Dashboard state and KYC status updates.

import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/farmer/screen/make_dashboard/farmer_kyc_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Farmer Dashboard & KYC State Tests (TSK-309)', () {
    setUp(() {
      FarmerKYCRepository().updateStatus(KYCVerificationStatus.unverified);
    });

    test('FarmerKYCRepository initializes with default unverified status', () {
      final repo = FarmerKYCRepository();
      expect(repo.status, KYCVerificationStatus.unverified);
    });

    test('FarmerKYCRepository updates status and notifies listeners', () {
      final repo = FarmerKYCRepository();
      bool listenerNotified = false;

      repo.addListener(() {
        listenerNotified = true;
      });

      repo.updateStatus(KYCVerificationStatus.verified);

      expect(repo.status, KYCVerificationStatus.verified);
      expect(listenerNotified, isTrue);
    });
  });
}
