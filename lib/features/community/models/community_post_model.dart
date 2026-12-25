import 'dart:convert';
import 'dart:typed_data';

/// A single post in the community feed, shared by every actor (farmer,
/// buyer, wholesaler, vet/expert, logistic provider).
///
/// [authorName] / [authorRoleLabel] describe who created the post (blank
/// for posts built before author details were captured; the feed card
/// falls back to "You"). Photos picked in the composer are held in
/// memory in [photoBytes]; photos loaded back from the database arrive
/// as [photoUrls] (Firebase Storage) and/or base64-decoded
/// [photoBytes]. [photoCount] counts both.
class CommunityPost {
  final String? id;
  final String? authorId;
  final String authorName;
  final String? authorRoleLabel;
  final String title;
  final String content;
  final List<Uint8List> photoBytes;
  final List<String> photoUrls;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;

  const CommunityPost({
    this.id,
    this.authorId,
    this.authorName = '',
    this.authorRoleLabel,
    required this.title,
    required this.content,
    this.photoBytes = const [],
    this.photoUrls = const [],
    required this.createdAt,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  /// Total photos on this post, whether held as bytes or hosted URLs.
  int get photoCount => photoBytes.length + photoUrls.length;

  /// True when there is nothing worth publishing: no title, no content
  /// and no photos.
  bool get isEmptyPost =>
      title.trim().isEmpty && content.trim().isEmpty && photoCount == 0;

  CommunityPost copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorRoleLabel,
    String? title,
    String? content,
    List<Uint8List>? photoBytes,
    List<String>? photoUrls,
    DateTime? createdAt,
    int? likeCount,
    int? commentCount,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorRoleLabel: authorRoleLabel ?? this.authorRoleLabel,
      title: title ?? this.title,
      content: content ?? this.content,
      photoBytes: photoBytes ?? this.photoBytes,
      photoUrls: photoUrls ?? this.photoUrls,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
    );
  }

  /// Map written to the `community_posts` Firestore collection.
  ///
  /// Photos are normally uploaded to Firebase Storage and referenced by
  /// [photoUrls]; [photoBase64] is only populated as a fallback when
  /// Storage upload was not possible.
  Map<String, dynamic> toFirestoreMap({List<String> photoBase64 = const []}) {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorRoleLabel': authorRoleLabel,
      'title': title,
      'content': content,
      'photoUrls': photoUrls,
      'photoBase64': photoBase64,
      'createdAt': createdAt,
      'likeCount': likeCount,
      'commentCount': commentCount,
    };
  }

  /// Builds a post from a `community_posts` document. Tolerates the
  /// timestamp being a Firestore Timestamp, a DateTime or an ISO string,
  /// and base64 photos being absent or malformed.
  static CommunityPost fromFirestoreMap(Map<String, dynamic> map, String id) {
    final bytes = <Uint8List>[];
    final rawBase64 = map['photoBase64'];
    if (rawBase64 is List) {
      for (final entry in rawBase64) {
        if (entry is! String || entry.isEmpty) continue;
        try {
          bytes.add(Uint8List.fromList(base64Decode(entry)));
        } catch (_) {
          // Skip a corrupt photo rather than failing the whole feed.
        }
      }
    }

    final rawUrls = map['photoUrls'];
    final urls = rawUrls is List
        ? rawUrls.whereType<String>().where((u) => u.isNotEmpty).toList()
        : <String>[];

    return CommunityPost(
      id: id,
      authorId: map['authorId'] as String?,
      authorName: (map['authorName'] as String?) ?? '',
      authorRoleLabel: map['authorRoleLabel'] as String?,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      photoBytes: bytes,
      photoUrls: urls,
      createdAt: _parseCreatedAt(map['createdAt']),
      likeCount: (map['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
    );
  }

  static DateTime _parseCreatedAt(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    // Firestore Timestamp (handled dynamically so this model does not
    // depend on cloud_firestore).
    try {
      final dynamic converted = (value as dynamic).toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      // Fall through to now().
    }
    return DateTime.now();
  }
}
