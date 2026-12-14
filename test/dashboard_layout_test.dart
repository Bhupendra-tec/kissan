import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/kyc/expert/screens/permanent_expert_dashboard.dart';
import 'package:kissan/features/kyc/shared/theme/kyc_theme.dart';
import 'package:kissan/features/logistics/screens/permanent_logistics_dashboard.dart';

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('vet dashboard uses farmer/buyer layout with its own content', (
    tester,
  ) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      const MaterialApp(
        home: ExpertDashboardPage(
          name: 'Dr. Test',
          currentStatus: KYCVerificationStatus.verified,
        ),
      ),
    );
    await tester.pump();

    // Shared top bar / greeting / weather / quick-actions arrangement.
    expect(find.text('Kisan'), findsOneWidget);
    expect(find.text('Nepal Krishi'), findsOneWidget);
    expect(find.text('QUICK ACTIONS'), findsOneWidget);
    expect(find.text('Instant Access'), findsOneWidget);
    expect(find.text('Bharatpur Valley • Updated now'), findsOneWidget);
    expect(find.text('Simulate Approval'), findsNothing);

    // Vet content preserved, now as quick-action cards.
    expect(find.text('औषधी सूची'), findsOneWidget);
    expect(find.text('रोग स्क्यानर'), findsOneWidget);
    expect(find.text('प्रमाणपत्र'), findsOneWidget);
    expect(find.text('गोठ निरीक्षण'), findsOneWidget);
    expect(find.text('#KC-8910'), findsOneWidget);
  });

  testWidgets(
    'logistics dashboard uses farmer/buyer layout with its own content',
    (tester) async {
      _useTallSurface(tester);

      await tester.pumpWidget(
        const MaterialApp(home: TransporterDashboardPage()),
      );
      await tester.pump();

      // Shared top bar / greeting / weather / quick-actions arrangement.
      expect(find.text('Kisan'), findsOneWidget);
      expect(find.text('Nepal Krishi'), findsOneWidget);
      expect(find.text('QUICK ACTIONS'), findsOneWidget);
      expect(find.text('Kathmandu • Updated now'), findsOneWidget);
      expect(find.text('Simulate Approval'), findsOneWidget);

      // Logistics content preserved, now as quick-action cards.
      expect(find.text('Namaste, Logistics Partner'), findsOneWidget);
      expect(find.text('Fuel Log'), findsOneWidget);
      expect(find.text('NVC Helpline'), findsOneWidget);
      expect(find.text('Toll Pass'), findsOneWidget);
      expect(find.text('Freight Bids'), findsOneWidget);
      expect(find.text('Accept Bid'), findsOneWidget);
      expect(find.text('RECENT SETTLEMENTS'), findsOneWidget);
    },
  );
}
