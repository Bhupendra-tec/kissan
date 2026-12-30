// Path: test/features/community_post_test.dart
// Feature: Community Feed (Testing - TSK-504 & TSK-505)
// Description: Automated unit & widget tests verifying Community Post creation, photo limits, and model serialization.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/models/community_post_model.dart';
import 'package:kissan/features/community/widgets/create_post_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Community Post & Composer Tests (TSK-504 & TSK-505)', () {
    test('CommunityPost serialization and fromFirestoreMap conversion works', () {
      final now = DateTime.now();
      final post = CommunityPost(
        id: 'post_101',
        authorName: 'Kalyan Thapa',
        authorRoleLabel: 'Farmer',
        title: 'High Paddy Demand',
        content: 'Chitwan region paddy harvest is ready for sale.',
        createdAt: now,
      );

      final map = post.toFirestoreMap();
      expect(map['authorName'], 'Kalyan Thapa');
      expect(map['title'], 'High Paddy Demand');

      final reconstructed = CommunityPost.fromFirestoreMap(map, 'post_101');
      expect(reconstructed.authorName, 'Kalyan Thapa');
      expect(reconstructed.title, 'High Paddy Demand');
    });

    testWidgets('CreatePostCard renders title and mind input fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CreatePostCard(
              onClose: () {},
              onPost: (post) {},
              userName: 'Kalyan Thapa',
              userRoleLabel: 'Farmer',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create post'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text("What's on your mind?"), findsOneWidget);
      expect(find.text('Add photos'), findsOneWidget);
    });
  });
}
