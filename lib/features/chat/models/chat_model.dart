import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String id;
  final List<String> participants;
  final Map<String, String> participantNames;
  final Map<String, String> participantImages;
  final String lastMessage;
  final String lastMessageType;
  final String? lastMessageSenderId;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCount;

  const ChatModel({
    required this.id,
    required this.participants,
    required this.participantNames,
    required this.participantImages,
    required this.lastMessage,
    required this.lastMessageType,
    this.lastMessageSenderId,
    this.lastMessageAt,
    required this.unreadCount,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ChatModel(
      id: documentId,
      participants: List<String>.from(map['participants'] ?? const []),
      participantNames: Map<String, String>.from(
        map['participantNames'] ?? const {},
      ),
      participantImages: Map<String, String>.from(
        map['participantImages'] ?? const {},
      ),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageType: map['lastMessageType'] ?? 'text',
      lastMessageSenderId: map['lastMessageSenderId'],
      lastMessageAt: (map['lastMessageAt'] as Timestamp?)?.toDate(),
      unreadCount: (map['unreadCount'] as Map<String, dynamic>? ?? {}).map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
    );
  }

  String otherParticipantId(String currentUserId) {
    return participants.firstWhere(
      (uid) => uid != currentUserId,
      orElse: () => '',
    );
  }
}
