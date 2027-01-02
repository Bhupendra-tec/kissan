import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../chat/models/chat_model.dart';
import '../../chat/repositories/chat_repository.dart';
import '../../chat/screens/chat_screen.dart';

class UserProfileDetailScreen extends StatefulWidget {
  final String userId;

  const UserProfileDetailScreen({super.key, required this.userId});

  @override
  State<UserProfileDetailScreen> createState() =>
      _UserProfileDetailScreenState();
}

class _UserProfileDetailScreenState extends State<UserProfileDetailScreen> {
  static const Color _green = Color(0xFF15963F);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ChatRepository _chatRepository = ChatRepository();

  late Future<DocumentSnapshot<Map<String, dynamic>>> _profileFuture;
  bool _openingChat = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = _firestore.collection('users').doc(widget.userId).get();
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'farmer':
        return 'Farmer';
      case 'buyer':
        return 'Buyer';
      case 'wholesaler':
        return 'Wholesaler';
      case 'vet':
        return 'Vet / Agriculture Expert';
      case 'logisticProvider':
        return 'Logistic Provider';
      default:
        return 'Kissan Member';
    }
  }

  String _locationLabel(Map<String, dynamic> data) {
    final parts = [data['address'], data['district'], data['province']]
        .map((value) => value?.toString().trim() ?? '')
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();

    return parts.join(', ');
  }

  Future<void> _openChat(Map<String, dynamic> otherUser) async {
    if (_openingChat) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _showMessage('Please sign in to start a conversation.');
      return;
    }

    if (currentUser.uid == widget.userId) {
      _showMessage('You cannot start a chat with yourself.');
      return;
    }

    setState(() => _openingChat = true);

    try {
      final otherName =
          otherUser['fullName']?.toString().trim().isNotEmpty == true
          ? otherUser['fullName'].toString().trim()
          : 'Kissan User';

      final otherImage = otherUser['profileImage']?.toString() ?? '';

      final chatId = await _chatRepository.getOrCreateChat(
        otherUserId: widget.userId,
        currentUserName: currentUser.displayName ?? 'Kissan User',
        otherUserName: otherName,
        currentUserImage: currentUser.photoURL,
        otherUserImage: otherImage,
      );

      final chatSnapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .get();

      if (!chatSnapshot.exists || !mounted) {
        throw Exception('Could not open this conversation.');
      }

      final chat = ChatModel.fromMap(chatSnapshot.data()!, chatSnapshot.id);

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chat: chat,
            otherUserId: widget.userId,
            otherUserName: otherName,
            otherUserImage: otherImage,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        _showMessage('Could not open chat. Please try again.');
        debugPrint('Open chat error: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _openingChat = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF303830)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _green),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Could not load this profile.'));
          }

          final document = snapshot.data;

          if (document == null || !document.exists || document.data() == null) {
            return const Center(child: Text('Profile not found.'));
          }

          final data = document.data()!;

          final accountStatus = data['accountStatus']?.toString().toLowerCase();
          final kycStatus = data['kycStatus']?.toString().toLowerCase();

          if (accountStatus != 'active' || kycStatus != 'approved') {
            return const Center(
              child: Text('This profile is currently unavailable.'),
            );
          }

          final name = data['fullName']?.toString().trim().isNotEmpty == true
              ? data['fullName'].toString().trim()
              : 'Kissan User';

          final role = data['role']?.toString() ?? '';
          final imageUrl = data['profileImage']?.toString() ?? '';
          final location = _locationLabel(data);
          final bio = data['bio']?.toString().trim() ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE6ECE8)),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: const Color(0xFFE5F3E9),
                        backgroundImage: imageUrl.isNotEmpty
                            ? NetworkImage(imageUrl)
                            : null,
                        child: imageUrl.isEmpty
                            ? const Icon(Icons.person, size: 48, color: _green)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _roleLabel(role),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _openingChat
                              ? null
                              : () => _openChat(data),
                          style: FilledButton.styleFrom(
                            backgroundColor: _green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _openingChat
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.chat_bubble_outline),
                          label: Text(
                            _openingChat ? 'Opening chat...' : 'Message',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (location.isNotEmpty || bio.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE6ECE8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'About',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (location.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _infoRow(Icons.location_on_outlined, location),
                        ],
                        if (bio.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            bio,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Color(0xFF303830),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
