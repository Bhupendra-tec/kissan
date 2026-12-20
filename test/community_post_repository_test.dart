import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/models/community_post_model.dart';
import 'package:kissan/features/community/screens/community_feed_screen.dart';
import 'package:kissan/features/community/services/community_post_repository.dart';

final _png1x1 = Uint8List.fromList([
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, //
  0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, //
  0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 0, 1, 0, 0, 5, //
  0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]);

CommunityPost _samplePost() {
  return CommunityPost(
    id: CommunityPostRepository.newPostId(),
    authorId: 'vet-uid-1',
    authorName: 'Dr Sameer',
    authorRoleLabel: 'Vet or Agriculture Expert',
    title: 'Cattle vaccination drive',
    content: 'Free vaccination camp this Sunday',
    photoBytes: [_png1x1],
    photoUrls: const ['https://example.com/community/photo_0.jpg'],
    createdAt: DateTime.utc(2026, 12, 16, 10, 30),
    likeCount: 3,
  );
}

void main() {
  setUp(() {
    CommunityPostRepository.shared().clearPosts();
  });

  test('shared() is one instance: a post added for one actor is visible '
      'to every other actor', () {
    final vetSide = CommunityPostRepository.shared();
    final farmerSide = CommunityPostRepository.shared();
    expect(identical(vetSide, farmerSide), isTrue);

    vetSide.addPost(_samplePost());

    expect(farmerSide.posts, hasLength(1));
    expect(farmerSide.posts.single.title, 'Cattle vaccination drive');
    expect(farmerSide.posts.single.authorName, 'Dr Sameer');
  });

  test('newPostId is unique across many posts', () {
    final ids = List.generate(200, (_) => CommunityPostRepository.newPostId());
    expect(ids.toSet(), hasLength(200));
  });

  test('Firestore map round-trip preserves post, urls and photos', () {
    final post = _samplePost();
    final map = post.toFirestoreMap(
      photoBase64: [base64Encode(_png1x1), base64Encode(_png1x1)],
    );

    final restored = CommunityPost.fromFirestoreMap(map, post.id!);

    expect(restored.id, post.id);
    expect(restored.authorId, 'vet-uid-1');
    expect(restored.authorName, 'Dr Sameer');
    expect(restored.authorRoleLabel, 'Vet or Agriculture Expert');
    expect(restored.title, 'Cattle vaccination drive');
    expect(restored.content, 'Free vaccination camp this Sunday');
    expect(restored.photoUrls, post.photoUrls);
    expect(restored.photoBytes, hasLength(2));
    expect(restored.photoBytes.first, _png1x1);
    expect(restored.photoCount, 3);
    expect(restored.createdAt, post.createdAt);
    expect(restored.likeCount, 3);
  });

  test('loadFromDatabase is a safe no-op without Firebase and keeps '
      'local posts', () async {
    final repository = CommunityPostRepository();
    repository.addPost(_samplePost());

    await repository.loadFromDatabase();

    expect(repository.posts, hasLength(1));
    expect(repository.posts.single.title, 'Cattle vaccination drive');
  });

  testWidgets('a database-loaded post renders in an unverified user feed', (
    tester,
  ) async {
    final stored = _samplePost().toFirestoreMap(
      photoBase64: [base64Encode(_png1x1), base64Encode(_png1x1)],
    );
    final loaded = CommunityPost.fromFirestoreMap(stored, 'post-from-db');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityFeedScreen(
            userName: 'Ravi Farmer',
            userRoleLabel: 'Farmer',
            initialPosts: [loaded],
          ),
        ),
      ),
    );

    expect(find.text('Cattle vaccination drive'), findsOneWidget);
    expect(find.text('Free vaccination camp this Sunday'), findsOneWidget);
    expect(find.text('Dr Sameer'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(3));
  });
}
