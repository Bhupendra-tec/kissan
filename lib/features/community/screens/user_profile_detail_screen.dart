import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/community_post_repository.dart';
import '../models/community_post_model.dart';
import '../widgets/community_post_card.dart';

const _kGreen = Color(0xFF15963F);
const _kBorder = Color(0xFFE6ECE8);
const _kMuted = Color(0xFF7A8A80);
const _kDark = Color(0xFF1A1A1A);
const _kBg = Color(0xFFF5F7F5);

class UserProfileDetailScreen extends StatefulWidget {
  const UserProfileDetailScreen({
    super.key,
    required this.userId,
    this.userName,
    this.role,
    this.avatarUrl,
    this.bio,
    this.address,
    this.phone,
    this.email,
  });

  final String userId;
  final String? userName;
  final String? role;
  final String? avatarUrl;
  final String? bio;
  final String? address;
  final String? phone;
  final String? email;

  @override
  State<UserProfileDetailScreen> createState() => _UserProfileDetailScreenState();
}

class _UserProfileDetailScreenState extends State<UserProfileDetailScreen> {
  late Future<Map<String, dynamic>?> _future;
  final CommunityPostRepository _repository = CommunityPostRepository.shared();

  @override
  void initState() {
    super.initState();
    _future = _fetch();
    _repository.addListener(_onRepositoryChanged);
  }

  void _onRepositoryChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepositoryChanged);
    super.dispose();
  }

  Future<Map<String, dynamic>?> _fetch() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!;
      }
      if (widget.userName != null && widget.userName!.isNotEmpty) {
        final q = await FirebaseFirestore.instance
            .collection('users')
            .where('fullName', isEqualTo: widget.userName!)
            .limit(1)
            .get();
        if (q.docs.isNotEmpty) {
          return q.docs.first.data();
        }
      }
    } catch (_) {}

    if (widget.userName != null && widget.userName!.isNotEmpty) {
      return {
        'fullName': widget.userName,
        'role': widget.role ?? '',
        'profileImage': widget.avatarUrl,
        'address': widget.address,
        'bio': widget.bio,
      };
    }

    return null;
  }

  List<CommunityPost> _userPosts() {
    final uid = widget.userId;
    final repo = CommunityPostRepository.shared();
    return repo.posts.where((p) {
      return p.authorId != null && p.authorId!.isNotEmpty && p.authorId == uid;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Widget _stat(String label, int value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _kDark),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: _kMuted)),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData? icon,
    required Color bg,
    required Color fg,
    required VoidCallback onPressed,
    bool outlined = false,
  }) {
    return Expanded(
      child: SizedBox(
        height: 38,
        child: outlined
            ? OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 16, color: fg),
                label: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: fg),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              )
            : ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: bg,
                  foregroundColor: fg,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
      ),
    );
  }

  Widget _buildProfileBody(Map<String, dynamic>? data) {
    final name = (data?['fullName'] ?? widget.userName ?? 'User').toString();
    final role = (data?['role'] ?? widget.role ?? '').toString();
    final avatar = (data?['profileImage'] ?? widget.avatarUrl) as String?;
    final address = (data?['address'] ?? widget.address) as String?;
    final bio = (data?['bio'] ?? widget.bio) as String?;
    final posts = _userPosts();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 52,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: avatar != null && avatar.isNotEmpty ? NetworkImage(avatar) : null,
            child: (avatar == null || avatar.isEmpty)
                ? const Icon(Icons.person, color: _kGreen, size: 52)
                : null,
          ),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _kDark)),
          if (role.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(role, style: const TextStyle(fontSize: 14, color: _kMuted)),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              children: [
                _stat('Posts', posts.length),
                _stat('Followers', 0),
                _stat('Following', 0),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _actionBtn(
                  label: 'Follow',
                  icon: null,
                  bg: _kGreen,
                  fg: Colors.white,
                  onPressed: () {
                    // FUTURE: integrate follow/unfollow logic here.
                  },
                ),
                const SizedBox(width: 12),
                _actionBtn(
                  label: 'Message',
                  icon: Icons.send_outlined,
                  bg: Colors.transparent,
                  fg: _kGreen,
                  outlined: true,
                  onPressed: () {
                    // FUTURE: integrate chat navigation here.
                  },
                ),
              ],
            ),
          ),
          if (bio != null && bio.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(bio, style: const TextStyle(fontSize: 14, color: _kDark, height: 1.4)),
              ),
            ),
          ],
          if (address != null && address.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: _kGreen, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(address, style: const TextStyle(fontSize: 13, color: _kMuted))),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(color: _kBorder, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Text('Posts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _kDark)),
                const Spacer(),
                Text('${posts.length} posts', style: const TextStyle(fontSize: 12, color: _kMuted)),
              ],
            ),
          ),
          if (posts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('No posts yet', style: TextStyle(color: _kMuted, fontSize: 14))),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: posts.map((p) => CommunityPostCard(post: p)).toList(),
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kGreen,
        foregroundColor: Colors.white,
        title: const Text('Profile'),
        centerTitle: false,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _kGreen));
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load profile'));
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('Profile not found'));
          }
          return _buildProfileBody(data);
        },
      ),
    );
  }
}
