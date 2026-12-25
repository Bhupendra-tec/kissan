import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const _kGreen = Color(0xFF15963F);
const _kCard = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE6ECE8);
const _kMuted = Color(0xFF7A8A80);
const _kDark = Color(0xFF1A1A1A);

class UserProfileDetailScreen extends StatefulWidget {
  const UserProfileDetailScreen({super.key, required this.userId, this.userName});

  final String userId;
  final String? userName;

  @override
  State<UserProfileDetailScreen> createState() => _UserProfileDetailScreenState();
}

class _UserProfileDetailScreenState extends State<UserProfileDetailScreen> {
  late Future<DocumentSnapshot<Map<String, dynamic>>?> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _fetch() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();
    if (doc.exists) return doc;
    if (widget.userName != null && widget.userName!.isNotEmpty) {
      final q = await FirebaseFirestore.instance
          .collection('users')
          .where('fullName', isEqualTo: widget.userName)
          .limit(1)
          .get();
      if (q.docs.isNotEmpty) return q.docs.first;
    }
    return doc;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: _kGreen,
        foregroundColor: Colors.white,
        title: const Text('Profile'),
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _kGreen));
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load profile'));
          }
          final doc = snapshot.data;
          if (doc == null || !doc.exists || doc.data() == null) {
            return const Center(child: Text('Profile not found'));
          }
          final data = doc.data()!;
          final name = (data['fullName'] ?? '').toString();
          final role = (data['role'] ?? '').toString();
          final avatar = data['profileImage'] as String?;
          final email = data['email'] as String?;
          final phone = data['phoneNumber'] as String?;
          final address = data['address'] as String?;
          final bio = data['bio'] as String?;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _kBorder),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                    child: avatar == null
                        ? const Icon(Icons.person, color: _kGreen, size: 50)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _kDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    style: const TextStyle(fontSize: 14, color: _kMuted),
                  ),
                  const SizedBox(height: 16),
                  if (address != null && address.isNotEmpty)
                    _row(Icons.location_on, address),
                  if (phone != null && phone.isNotEmpty)
                    _row(Icons.phone, phone),
                  if (email != null && email.isNotEmpty)
                    _row(Icons.email, email),
                  if (bio != null && bio.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        bio,
                        style: const TextStyle(fontSize: 14, color: _kDark),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: _kGreen, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14, color: _kDark)),
          ),
        ],
      ),
    );
  }
}
