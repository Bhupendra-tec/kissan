import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String type;
  final String text;
  final String? imageUrl;
  final DateTime? createdAt;
  final bool isRead;

  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.type,
    required this.text,
    this.imageUrl,
    this.createdAt,
    required this.isRead,
  });

  factory ChatMessageModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return ChatMessageModel(
      id: documentId,
      senderId: map['senderId'] ?? '',
      type: map['type'] ?? 'text',
      text: map['text'] ?? '',
      imageUrl: map['imageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      isRead: map['isRead'] ?? false,
    );
  }
}
