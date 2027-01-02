import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/chat_model.dart';
import '../models/chat_message_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ChatRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection('chats');

  String get _currentUserId {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to use chat.');
    }
    return user.uid;
  }

  /// Creates a stable ID for a pair of users.
  String createChatId(String firstUid, String secondUid) {
    final ids = [firstUid, secondUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  /// Creates a conversation if it does not already exist.
  /// Repeated calls for the same pair return the same conversation.
  Future<String> getOrCreateChat({
    required String otherUserId,
    required String currentUserName,
    required String otherUserName,
    String? currentUserImage,
    String? otherUserImage,
  }) async {
    final currentUid = _currentUserId;

    if (otherUserId.isEmpty || otherUserId == currentUid) {
      throw Exception('Invalid chat participant.');
    }

    final chatId = createChatId(currentUid, otherUserId);
    final chatRef = _chats.doc(chatId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(chatRef);

      if (snapshot.exists) {
        final data = snapshot.data()!;
        final participants = List<String>.from(
          data['participants'] ?? const [],
        );

        if (!participants.contains(currentUid) ||
            !participants.contains(otherUserId)) {
          throw Exception('Invalid conversation participants.');
        }

        return;
      }

      transaction.set(chatRef, {
        'participants': [currentUid, otherUserId]..sort(),
        'participantNames': {
          currentUid: currentUserName,
          otherUserId: otherUserName,
        },
        'participantImages': {
          currentUid: currentUserImage ?? '',
          otherUserId: otherUserImage ?? '',
        },
        'lastMessage': '',
        'lastMessageType': 'text',
        'lastMessageSenderId': null,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'unreadCount': {currentUid: 0, otherUserId: 0},
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return chatId;
  }

  /// Real-time conversations belonging to the signed-in user.
  Stream<List<ChatModel>> watchChats() {
    final uid = _currentUserId;

    return _chats
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Real-time messages for one conversation.
  Stream<List<ChatMessageModel>> watchMessages(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessageModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Sends a text message and updates the conversation preview atomically.
  Future<void> sendTextMessage({
    required String chatId,
    required String text,
  }) async {
    final uid = _currentUserId;
    final messageText = text.trim();

    if (messageText.isEmpty) return;

    final chatRef = _chats.doc(chatId);
    final messageRef = chatRef.collection('messages').doc();

    await _firestore.runTransaction((transaction) async {
      final chatSnapshot = await transaction.get(chatRef);

      if (!chatSnapshot.exists) {
        throw Exception('Conversation not found.');
      }

      final chatData = chatSnapshot.data()!;
      final participants = List<String>.from(
        chatData['participants'] ?? const [],
      );

      if (!participants.contains(uid) || participants.length != 2) {
        throw Exception('You are not a participant in this conversation.');
      }

      final recipientUid = participants.firstWhere((id) => id != uid);

      final unreadCounts = Map<String, dynamic>.from(
        chatData['unreadCount'] ?? {},
      );

      final recipientUnread =
          (unreadCounts[recipientUid] as num?)?.toInt() ?? 0;

      unreadCounts[recipientUid] = recipientUnread + 1;

      transaction.set(messageRef, {
        'senderId': uid,
        'type': 'text',
        'text': messageText,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      transaction.update(chatRef, {
        'lastMessage': messageText,
        'lastMessageType': 'text',
        'lastMessageSenderId': uid,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'unreadCount': unreadCounts,
      });
    });
  }

  /// Sends an uploaded image and updates the conversation preview atomically.
  Future<void> sendImageMessage({
    required String chatId,
    required String imageUrl,
  }) async {
    final uid = _currentUserId;

    if (imageUrl.trim().isEmpty) {
      throw Exception('Invalid image URL.');
    }

    final chatRef = _chats.doc(chatId);
    final messageRef = chatRef.collection('messages').doc();

    await _firestore.runTransaction((transaction) async {
      final chatSnapshot = await transaction.get(chatRef);

      if (!chatSnapshot.exists) {
        throw Exception('Conversation not found.');
      }

      final chatData = chatSnapshot.data()!;
      final participants = List<String>.from(
        chatData['participants'] ?? const [],
      );

      if (!participants.contains(uid) || participants.length != 2) {
        throw Exception('You are not a participant in this conversation.');
      }

      final recipientUid = participants.firstWhere((id) => id != uid);

      final unreadCounts = Map<String, dynamic>.from(
        chatData['unreadCount'] ?? {},
      );

      final recipientUnread =
          (unreadCounts[recipientUid] as num?)?.toInt() ?? 0;

      unreadCounts[recipientUid] = recipientUnread + 1;

      transaction.set(messageRef, {
        'senderId': uid,
        'type': 'image',
        'text': '',
        'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      transaction.update(chatRef, {
        'lastMessage': 'Photo',
        'lastMessageType': 'image',
        'lastMessageSenderId': uid,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'unreadCount': unreadCounts,
      });
    });
  }

  /// Marks messages received by the current user as read.
  Future<void> markMessagesAsRead(String chatId) async {
    final uid = _currentUserId;
    final chatRef = _chats.doc(chatId);
    final messagesRef = chatRef.collection('messages');

    final unreadSnapshot = await messagesRef
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    var updateCount = 0;

    for (final doc in unreadSnapshot.docs) {
      if (doc.data()['senderId'] != uid) {
        batch.update(doc.reference, {'isRead': true});
        updateCount++;
      }
    }

    if (updateCount > 0) {
      batch.update(chatRef, {'unreadCount.$uid': 0});

      await batch.commit();
    }
  }
}
