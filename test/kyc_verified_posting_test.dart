import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/buyer/screen/make_dashboard/buyer_kyc_repository.dart'
    as buyer_kyc;
import 'package:kissan/features/community/widgets/create_post_card.dart';
import 'package:kissan/features/farmer/screen/make_dashboard/farmer_kyc_repository.dart'
    as farmer_kyc;
import 'package:kissan/features/home/screens/main_navigation_screen.dart';
import 'package:kissan/features/kyc/expert/expert_kyc_repository.dart';
import 'package:kissan/features/kyc/expert/screens/permanent_expert_dashboard.dart';
import 'package:kissan/features/kyc/shared/theme/kyc_theme.dart';
import 'package:kissan/features/kyc/wholesaler/screens/temporary_wholesaler_dashboard.dart';
import 'package:kissan/features/kyc/wholesaler/wholesaler_kyc_repository.dart';
import 'package:kissan/features/logistics/models/logistics_session.dart';
import 'package:kissan/features/logistics/screens/permanent_logistics_dashboard.dart';

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Farmer/buyer dashboards load network avatars, which fail with HTTP
/// 400 under the test binding. Ignore only those image-load errors.
void _ignoreNetworkImageErrors() {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception is NetworkImageLoadException) {
      return;
    }
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

/// Dismisses the post-frame "Complete your KYC" prompt if it appeared.
Future<void> _dismissKycPromptIfShown(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final later = find.text('Later');
  if (later.evaluate().isNotEmpty) {
    await tester.tap(later);
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _goToCommunityAndTapCreatePost(WidgetTester tester) async {
  await tester.tap(find.text('Community'), warnIfMissed: false);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Create post'), warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ExpertKYCRepository().updateStatus(KYCVerificationStatus.unverified);
    WholesalerKYCRepository().updateStatus(KYCVerificationStatus.unverified);
    LogisticsSession.instance.signOut();
    farmer_kyc.FarmerKYCRepository()
        .updateStatus(KYCVerificationStatus.unverified);
    buyer_kyc.BuyerKYCRepository()
        .updateStatus(KYCVerificationStatus.unverified);
    farmer_kyc.FarmerKYCRepository().updateStatus(
      KYCVerificationStatus.unverified,
    );
    buyer_kyc.BuyerKYCRepository().updateStatus(
      KYCVerificationStatus.unverified,
    );
  });

  testWidgets('vet: tapping Verified on dashboard unlocks posting', (
    tester,
  ) async {
    _useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: ExpertDashboardPage(name: 'Dr Test')),
    );
    await _dismissKycPromptIfShown(tester);

    await tester.tap(
      find
          .descendant(
            of: find.byType(ExpertDashboardPage),
            matching: find.text('Verified'),
          )
          .first,
    );
    await tester.pump();

    expect(ExpertKYCRepository().status, KYCVerificationStatus.verified);
  });

  testWidgets('vet: verified KYC can create a post from the community tab', (
    tester,
  ) async {
    _useTallSurface(tester);
    ExpertKYCRepository().updateStatus(KYCVerificationStatus.verified);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(userRole: UserRole.vet, userName: 'Dr Test'),
      ),
    );
    await tester.pump();

    await _goToCommunityAndTapCreatePost(tester);

    expect(find.byType(CreatePostCard), findsOneWidget);
    expect(find.text('Your KYC has not been verified'), findsNothing);
  });

  testWidgets('vet: unverified KYC is blocked from posting', (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(userRole: UserRole.vet, userName: 'Dr Test'),
      ),
    );
    await _dismissKycPromptIfShown(tester);

    await _goToCommunityAndTapCreatePost(tester);

    expect(find.text('Your KYC has not been verified'), findsOneWidget);
    expect(find.byType(CreatePostCard), findsNothing);
  });

  testWidgets(
    'logistics: tapping Verified on dashboard persists to the session',
    (tester) async {
      _useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: TransporterDashboardPage()),
      );
      await tester.pump();

      await tester.tap(
        find
            .descendant(
              of: find.byType(TransporterDashboardPage),
              matching: find.text('Verified'),
            )
            .first,
      );
      await tester.pump();

      expect(
        LogisticsSession.instance.kycStatus,
        KYCVerificationStatus.verified,
      );
      expect(LogisticsSession.instance.isKycFilled, isTrue);
    },
  );

  testWidgets('logistics: verified KYC can create a post', (tester) async {
    _useTallSurface(tester);
    LogisticsSession.instance.setKycStatus(KYCVerificationStatus.verified);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(userRole: UserRole.logisticProvider),
      ),
    );
    await tester.pump();

    await _goToCommunityAndTapCreatePost(tester);

    expect(find.byType(CreatePostCard), findsOneWidget);
  });

  testWidgets('wholesaler: tapping Verified on dashboard unlocks posting', (
    tester,
  ) async {
    _useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: TemporaryWholesalerDashboard()),
    );
    await _dismissKycPromptIfShown(tester);

    await tester.tap(
      find
          .descendant(
            of: find.byType(TemporaryWholesalerDashboard),
            matching: find.text('Verified'),
          )
          .first,
    );
    await tester.pump();

    expect(WholesalerKYCRepository().status, KYCVerificationStatus.verified);
  });

  testWidgets('wholesaler: verified KYC can create a post', (tester) async {
    _useTallSurface(tester);
    WholesalerKYCRepository().updateStatus(KYCVerificationStatus.verified);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(userRole: UserRole.wholesaler),
      ),
    );
    await _dismissKycPromptIfShown(tester);

    await _goToCommunityAndTapCreatePost(tester);

    expect(find.byType(CreatePostCard), findsOneWidget);
  });

  testWidgets('farmer: verified KYC can create a post', (tester) async {
    _useTallSurface(tester);
    _ignoreNetworkImageErrors();
    farmer_kyc.FarmerKYCRepository()
        .updateStatus(KYCVerificationStatus.verified);
    farmer_kyc.FarmerKYCRepository().updateStatus(
      KYCVerificationStatus.verified,
    );

    await tester.pumpWidget(
      const MaterialApp(home: MainNavigationScreen(userRole: UserRole.farmer)),
    );
    await tester.pump();

    await _goToCommunityAndTapCreatePost(tester);

    expect(find.byType(CreatePostCard), findsOneWidget);
  });

  testWidgets('buyer: verified KYC can create a post', (tester) async {
    _useTallSurface(tester);
    _ignoreNetworkImageErrors();
    buyer_kyc.BuyerKYCRepository()
        .updateStatus(KYCVerificationStatus.verified);
    buyer_kyc.BuyerKYCRepository().updateStatus(
      KYCVerificationStatus.verified,
    );

    await tester.pumpWidget(
      const MaterialApp(home: MainNavigationScreen(userRole: UserRole.buyer)),
    );
    await tester.pump();

    await _goToCommunityAndTapCreatePost(tester);

    expect(find.byType(CreatePostCard), findsOneWidget);
  });
}
