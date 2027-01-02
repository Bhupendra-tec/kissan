import 'package:cloud_firestore/cloud_firestore.dart';

/// A single comment on a community post, stored in the
/// `community_posts/{postId}/comments` Firestore subcollection.
///
/// Each comment keeps a snapshot of the author's name and avatar URL at
/// the time it was written, so the comment card can render the author's
/// profile picture and name above the content without re-joining the
/// user profile collection.
class CommunityComment {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final String content;
  final DateTime createdAt;

  const CommunityComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.content,
    required this.createdAt,
  });

  CommunityComment copyWith({
    String? id,
    String? postId,
    String? userId,
    String? userName,
    String? userAvatarUrl,
    String? content,
    DateTime? createdAt,
  }) {
    return CommunityComment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Map written to the `comments` subcollection of a post document.
  Map<String, dynamic> toFirestoreMap() {
    return {
      'postId': postId,
      'userId': userId,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Builds a comment from a `comments` subcollection document.
  static CommunityComment fromFirestoreMap(Map<String, dynamic> map, String id) {
    return CommunityComment(
      id: id,
      postId: _asString(map['postId']) ?? '',
      userId: _asString(map['userId']) ?? '',
      userName: _asString(map['userName']) ?? '',
      userAvatarUrl: _asString(map['userAvatarUrl']),
      content: _asString(map['content']) ?? '',
      createdAt: _parseCreatedAt(map['createdAt']),
    );
  }

  /// Coerces a Firestore field to a nullable String without throwing when
  /// the field is missing, null, or stored as a non-string value.
  static String? _asString(dynamic value) {
    return value is String ? value : null;
  }

  static DateTime _parseCreatedAt(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    try {
      final dynamic converted = (value as dynamic).toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      // Fall through to now().
    }
    return DateTime.now();
  }
}
