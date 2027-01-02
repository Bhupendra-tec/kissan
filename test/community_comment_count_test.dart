import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/models/community_post_model.dart';
import 'package:kissan/features/community/screens/community_feed_screen.dart';
import 'package:kissan/features/community/screens/user_profile_detail_screen.dart';
import 'package:kissan/features/community/services/community_post_repository.dart';

CommunityPost _post({
  required String id,
  int commentCount = 0,
  int likeCount = 0,
  String authorId = 'author-1',
}) {
  return CommunityPost(
    id: id,
    authorId: authorId,
    authorName: 'Author',
    title: 'Post $id',
    content: 'Community post content',
    createdAt: DateTime.utc(2026, 1, 1),
    likeCount: likeCount,
    commentCount: commentCount,
  );
}

Widget _feed(CommunityPostRepository repository) {
  return MaterialApp(
    home: Scaffold(
      body: CommunityFeedScreen(
        postRepository: repository,
        isKycVerified: false,
      ),
    ),
  );
}

void main() {
  setUp(() {
    CommunityPostRepository.shared().clearPosts();
  });

  testWidgets('profile feed updates its count from the repository', (
    tester,
  ) async {
    final repository = CommunityPostRepository.shared();
    repository.addPost(_post(id: 'p1', commentCount: 5, authorId: 'user-1'));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UserProfileDetailScreen(userId: 'user-1', userName: 'User'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5'), findsOneWidget);

    repository.applyRemotePosts([
      _post(id: 'p1', commentCount: 6, authorId: 'user-1'),
    ]);
    await tester.pump();

    expect(find.text('6'), findsOneWidget);
    expect(find.text('5'), findsNothing);
  });

  testWidgets('feed count updates when a remote snapshot arrives', (
    tester,
  ) async {
    final repository = CommunityPostRepository([
      _post(id: 'p1', commentCount: 42),
    ]);

    await tester.pumpWidget(_feed(repository));
    await tester.pump();

    expect(find.text('42'), findsOneWidget);

    repository.applyRemotePosts([_post(id: 'p1', commentCount: 43)]);
    await tester.pump();

    expect(find.text('43'), findsOneWidget);
    expect(find.text('42'), findsNothing);
  });

  testWidgets('repeating the same remote snapshot does not double-increment', (
    tester,
  ) async {
    final repository = CommunityPostRepository([
      _post(id: 'p1', commentCount: 42),
    ]);

    await tester.pumpWidget(_feed(repository));
    await tester.pump();

    repository.applyRemotePosts([_post(id: 'p1', commentCount: 43)]);
    await tester.pump();
    repository.applyRemotePosts([_post(id: 'p1', commentCount: 43)]);
    await tester.pump();

    expect(find.text('43'), findsOneWidget);
    expect(find.text('44'), findsNothing);
  });

  testWidgets('a reload with an empty cache shows the Firestore counts', (
    tester,
  ) async {
    final repository = CommunityPostRepository([]);

    await tester.pumpWidget(_feed(repository));
    await tester.pump();
    expect(find.text('11'), findsNothing);

    repository.applyRemotePosts([_post(id: 'p1', commentCount: 11)]);
    await tester.pump();

    expect(find.text('11'), findsOneWidget);
  });

  testWidgets('count tracks multiple comment submissions without drift', (
    tester,
  ) async {
    final repository = CommunityPostRepository([
      _post(id: 'p1', commentCount: 10),
    ]);

    await tester.pumpWidget(_feed(repository));
    await tester.pump();

    for (final count in [11, 12, 13]) {
      repository.applyRemotePosts([_post(id: 'p1', commentCount: count)]);
      await tester.pump();
      expect(find.text('$count'), findsOneWidget);
    }

    expect(find.text('14'), findsNothing);
    expect(find.text('10'), findsNothing);
  });

  testWidgets('remote-only posts are shown with their stored counts', (
    tester,
  ) async {
    final repository = CommunityPostRepository([
      _post(id: 'p1', commentCount: 1),
    ]);

    await tester.pumpWidget(_feed(repository));
    await tester.pump();

    repository.applyRemotePosts([
      _post(id: 'p1', commentCount: 2),
      _post(id: 'p2', commentCount: 9),
    ]);
    await tester.pump();

    expect(find.text('9'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  test(
    'addComment leaves the count unchanged when Firebase is unavailable',
    () async {
      final repository = CommunityPostRepository([
        _post(id: 'p1', commentCount: 5),
      ]);

      final posted = await repository.addComment(
        'p1',
        'user-1',
        'User',
        content: 'A new comment',
      );

      expect(posted, isFalse);
      expect(repository.posts.single.commentCount, 5);
    },
  );

  test('local comment count assignment is idempotent', () {
    final repository = CommunityPostRepository([
      _post(id: 'p1', commentCount: 2),
    ]);
    var notifications = 0;
    repository.addListener(() => notifications++);

    repository.setLocalCommentCountForTesting('p1', 2);
    expect(notifications, 0);
    expect(repository.posts.single.commentCount, 2);

    repository.setLocalCommentCountForTesting('p1', 3);
    expect(notifications, 1);
    expect(repository.posts.single.commentCount, 3);

    repository.setLocalCommentCountForTesting('p1', 3);
    expect(notifications, 1);
    expect(repository.posts.single.commentCount, 3);
  });
}
