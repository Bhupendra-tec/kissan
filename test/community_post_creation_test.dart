import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/models/community_post_model.dart';
import 'package:kissan/features/community/screens/community_feed_screen.dart';
import 'package:kissan/features/community/services/community_post_repository.dart';
import 'package:kissan/features/community/widgets/community_post_card.dart';
import 'package:kissan/features/farmer/screen/make_dashboard/farmer_kyc_repository.dart'
    as farmer_kyc;
import 'package:kissan/features/community/widgets/create_post_card.dart';
import 'package:kissan/features/home/screens/main_navigation_screen.dart';
import 'package:kissan/features/kyc/expert/expert_kyc_repository.dart';
import 'package:kissan/features/kyc/shared/theme/kyc_theme.dart';
import 'package:kissan/shared/widgets/app_bottom_nav_bar.dart';

/// 1x1 transparent PNG, enough for Image.memory in tests.
final _png1x1 = Uint8List.fromList([
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, //
  0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, //
  0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 0, 1, 0, 0, 5, //
  0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]);

CommunityPost _post({
  String title = 'Seeded title',
  String content = 'Seeded body',
  int photoCount = 0,
  String authorName = 'Asha Verma',
  String? authorRoleLabel = 'Farmer',
}) {
  return CommunityPost(
    authorName: authorName,
    authorRoleLabel: authorRoleLabel,
    title: title,
    content: content,
    photoBytes: List.filled(photoCount, _png1x1),
    createdAt: DateTime.now(),
  );
}

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _tapBottomNavLabel(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBottomNavBar),
      matching: find.text(label),
    ),
  );
  await tester.pump();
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

void main() {
  setUp(() {
    ExpertKYCRepository().updateStatus(KYCVerificationStatus.unverified);
    farmer_kyc.FarmerKYCRepository().updateStatus(
      farmer_kyc.KYCVerificationStatus.unverified,
    );
    // The feed is backed by the one shared cross-actor store.
    CommunityPostRepository.shared().clearPosts();
  });

  testWidgets(
    'verified user posts title + content and it appears as a feed card',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CommunityFeedScreen(
              isKycVerified: true,
              userName: 'Asha Verma',
              userRoleLabel: 'Farmer',
            ),
          ),
        ),
      );

      await tester.tap(find.text('Create post'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Title'),
        'New wheat variety',
      );
      await tester.enterText(
        find.widgetWithText(TextField, "What's on your mind?"),
        'Sowed the new variety today',
      );
      await tester.tap(find.text('Post'));
      await tester.pump();

      expect(find.byType(CreatePostCard), findsNothing);
      expect(find.text('Post created successfully'), findsOneWidget);
      expect(find.byType(CommunityPostCard), findsOneWidget);
      expect(find.text('New wheat variety'), findsOneWidget);
      expect(find.text('Sowed the new variety today'), findsOneWidget);
      expect(find.text('Asha Verma'), findsOneWidget);
      expect(find.text('Like'), findsOneWidget);
      expect(find.text('Comment'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
    },
  );

  testWidgets('posting with no title, content or photos is blocked', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CommunityFeedScreen(isKycVerified: true)),
      ),
    );

    await tester.tap(find.text('Create post'));
    await tester.pump();
    await tester.tap(find.text('Post'));
    await tester.pump();

    expect(
      find.text('Please add a title, content, or photos first'),
      findsOneWidget,
    );
    expect(find.byType(CreatePostCard), findsOneWidget);
    expect(find.text('Connect with the Kissan community'), findsOneWidget);
  });

  testWidgets(
    'unverified user can see posts (incl. photos) but cannot create one',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommunityFeedScreen(
              isKycVerified: false,
              initialPosts: [_post(photoCount: 2)],
            ),
          ),
        ),
      );

      // See-only: the existing post is fully visible, photos included.
      expect(find.text('Seeded title'), findsOneWidget);
      expect(find.text('Seeded body'), findsOneWidget);
      expect(find.text('Asha Verma'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(2));

      await tester.tap(find.text('Create post'));
      await tester.pump();

      expect(find.text('Your KYC has not been verified'), findsOneWidget);
      expect(find.byType(CreatePostCard), findsNothing);
      expect(find.text('Seeded title'), findsOneWidget);
    },
  );

  testWidgets('five photos use the Facebook 2x2 grid with a +1 overlay', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityFeedScreen(
            isKycVerified: false,
            initialPosts: [_post(photoCount: 5)],
          ),
        ),
      ),
    );

    expect(find.text('+1'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(4));
  });

  testWidgets('three photos use the 1 large + 2 stacked Facebook layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityFeedScreen(
            isKycVerified: false,
            initialPosts: [_post(photoCount: 3)],
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsNWidgets(3));
    expect(find.text('+1'), findsNothing);
  });

  testWidgets('created post survives switching away from and back to the '
      'community tab', (tester) async {
    _useTallSurface(tester);
    ExpertKYCRepository().updateStatus(KYCVerificationStatus.verified);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(userRole: UserRole.vet, userName: 'Dr Test'),
      ),
    );
    await tester.pump();

    await _tapBottomNavLabel(tester, 'Community');
    await tester.tap(find.text('Create post'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Persistent post',
    );
    await tester.tap(find.text('Post'));
    await tester.pump();
    expect(find.text('Persistent post'), findsOneWidget);

    await _tapBottomNavLabel(tester, 'Home');
    await tester.pump();
    await _tapBottomNavLabel(tester, 'Community');
    await tester.pump();

    expect(find.text('Persistent post'), findsOneWidget);
  });

  testWidgets('unverified user via main navigation sees posts but the '
      'composer never opens', (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(userRole: UserRole.vet, userName: 'Dr Test'),
      ),
    );
    await tester.pump();
    await _dismissKycPromptIfShown(tester);

    await _tapBottomNavLabel(tester, 'Community');
    expect(find.text('Connect with the Kissan community'), findsOneWidget);

    await tester.tap(find.text('Create post'));
    await tester.pump();
    expect(find.text('Your KYC has not been verified'), findsOneWidget);
    expect(find.byType(CreatePostCard), findsNothing);
  });

  testWidgets('a vet post appears in a farmer feed instance (direct feed)', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CommunityFeedScreen(
            isKycVerified: true,
            userName: 'Dr Sameer',
            userRoleLabel: 'Vet or Agriculture Expert',
          ),
        ),
      ),
    );
    await tester.tap(find.text('Create post'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Vet tip for cattle',
    );
    await tester.tap(find.text('Post'));
    await tester.pump();
    expect(find.text('Vet tip for cattle'), findsOneWidget);

    // Fresh feed for a different actor: same shared posts, still gated.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CommunityFeedScreen(
            userName: 'Ravi Farmer',
            userRoleLabel: 'Farmer',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Vet tip for cattle'), findsOneWidget);
    expect(find.text('Dr Sameer'), findsOneWidget);

    await tester.tap(find.text('Create post'));
    await tester.pump();
    expect(find.text('Your KYC has not been verified'), findsOneWidget);
    expect(find.byType(CreatePostCard), findsNothing);
    expect(find.text('Vet tip for cattle'), findsOneWidget);
  });

  testWidgets('a vet post appears in the farmer actor feed via main '
      'navigation', (tester) async {
    _useTallSurface(tester);
    _ignoreNetworkImageErrors();
    ExpertKYCRepository().updateStatus(KYCVerificationStatus.verified);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(
          userRole: UserRole.vet,
          userName: 'Dr Sameer',
        ),
      ),
    );
    await tester.pump();
    await _dismissKycPromptIfShown(tester);

    await _tapBottomNavLabel(tester, 'Community');
    await tester.tap(find.text('Create post'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Shared across actors',
    );
    await tester.tap(find.text('Post'));
    await tester.pump();
    expect(find.text('Shared across actors'), findsOneWidget);

    // Same phone, different actor (as after logout + login as farmer):
    // a brand-new MainNavigationScreen for the farmer role.
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(
          userRole: UserRole.farmer,
          userName: 'Ravi Farmer',
        ),
      ),
    );
    await tester.pump();

    await _tapBottomNavLabel(tester, 'Community');
    expect(find.text('Shared across actors'), findsOneWidget);
    expect(find.text('Dr Sameer'), findsOneWidget);

    // Farmer is unverified: sees the vet post, cannot create one.
    await tester.tap(find.text('Create post'));
    await tester.pump();
    expect(find.text('Your KYC has not been verified'), findsOneWidget);
    expect(find.byType(CreatePostCard), findsNothing);
  });
}
