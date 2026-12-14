import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/screens/community_feed_screen.dart';
import 'package:kissan/features/community/widgets/create_post_card.dart';

void main() {
  testWidgets('shows empty feed, opens create-post card, posting dismisses it '
      'and shows confirmation', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CommunityFeedScreen())),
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
    await tester.tap(find.text('Post'));
    await tester.pump();

    expect(find.byType(CreatePostCard), findsNothing);
    expect(find.text('Post created successfully'), findsOneWidget);
  });
}
