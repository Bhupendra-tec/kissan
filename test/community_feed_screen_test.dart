import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/screens/community_feed_screen.dart';
import 'package:kissan/features/community/services/community_post_repository.dart';
import 'package:kissan/features/community/widgets/community_post_card.dart';
import 'package:kissan/features/community/widgets/create_post_card.dart';

void main() {
  setUp(() {
    // The feed defaults to the one shared, cross-actor store.
    CommunityPostRepository.shared().clearPosts();
  });

  testWidgets('shows empty feed, opens create-post card, posting dismisses it '
      'and shows confirmation', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CommunityFeedScreen(isKycVerified: true)),
      ),
    );

    expect(find.text('Create post'), findsOneWidget);
    expect(find.text('Connect with the Kissan community'), findsOneWidget);
    expect(find.byType(CreatePostCard), findsNothing);

    await tester.tap(find.text('Create post'));
    await tester.pump();

    expect(find.byType(CreatePostCard), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Post'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Hello farmers',
    );
    await tester.enterText(
      find.widgetWithText(TextField, "What's on your mind?"),
      'Wheat crop looks healthy this week',
    );
    await tester.tap(find.text('Post'));
    await tester.pump();

    expect(find.byType(CreatePostCard), findsNothing);
    expect(find.text('Post created successfully'), findsOneWidget);
    // The submitted post now appears as a card at the top of the feed.
    expect(find.byType(CommunityPostCard), findsOneWidget);
    expect(find.text('Hello farmers'), findsOneWidget);
    expect(find.text('Wheat crop looks healthy this week'), findsOneWidget);
    expect(find.text('Connect with the Kissan community'), findsNothing);
  });

  testWidgets('unverified KYC shows notification and does not open composer', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CommunityFeedScreen())),
    );

    await tester.tap(find.text('Create post'));
    await tester.pump();

    expect(find.text('Your KYC has not been verified'), findsOneWidget);
    expect(find.byType(CreatePostCard), findsNothing);
  });
}
