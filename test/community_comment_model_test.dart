import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/models/community_comment.dart';

void main() {
  test('fromFirestoreMap parses a well-formed document', () {
    final comment = CommunityComment.fromFirestoreMap(
      {
        'postId': 'post-1',
        'userId': 'user-1',
        'userName': 'Farmer',
        'userAvatarUrl': 'https://example.com/avatar.jpg',
        'content': 'Hello',
        'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 2, 3, 4)),
      },
      'comment-1',
    );

    expect(comment.id, 'comment-1');
    expect(comment.postId, 'post-1');
    expect(comment.userId, 'user-1');
    expect(comment.userName, 'Farmer');
    expect(comment.userAvatarUrl, 'https://example.com/avatar.jpg');
    expect(comment.content, 'Hello');
    expect(comment.createdAt.toUtc(), DateTime.utc(2026, 1, 2, 3, 4));
  });

  test('fromFirestoreMap tolerates missing fields', () {
    final comment = CommunityComment.fromFirestoreMap(<String, dynamic>{}, 'c');
    expect(comment.id, 'c');
    expect(comment.postId, '');
    expect(comment.userId, '');
    expect(comment.userName, '');
    expect(comment.userAvatarUrl, isNull);
    expect(comment.content, '');
    expect(comment.createdAt, isNotNull);
  });

  test('fromFirestoreMap tolerates non-string field values without throwing', () {
    final comment = CommunityComment.fromFirestoreMap(
      {
        'postId': 123,
        'userId': <String>['x'],
        'userName': {'name': 'x'},
        'userAvatarUrl': 999,
        'content': true,
        'createdAt': null,
      },
      'c',
    );

    expect(comment.postId, '');
    expect(comment.userId, '');
    expect(comment.userName, '');
    expect(comment.userAvatarUrl, isNull);
    expect(comment.content, '');
    expect(comment.createdAt, isNotNull);
  });

  test('fromFirestoreMap parses a string createdAt', () {
    final comment = CommunityComment.fromFirestoreMap(
      {'content': 'hi', 'createdAt': '2026-01-02T03:04:05.000Z'},
      'c',
    );
    expect(comment.content, 'hi');
    expect(comment.createdAt.year, 2026);
  });

  test('fromFirestoreMap handles a null createdAt', () {
    final comment = CommunityComment.fromFirestoreMap(
      {'content': 'hi', 'createdAt': null},
      'c',
    );
    expect(comment.content, 'hi');
    expect(comment.createdAt, isNotNull);
  });
}
