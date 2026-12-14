import 'dart:typed_data';

class CommunityPost {
  final String title;
  final String content;
  final List<Uint8List> photoBytes;
  final DateTime createdAt;

  const CommunityPost({
    required this.title,
    required this.content,
    this.photoBytes = const [],
    required this.createdAt,
  });
}
