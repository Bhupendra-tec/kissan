import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/community_post_repository.dart';
import '../models/community_post_model.dart';

const _kGreen = Color(0xFF15963F);
const _kCard = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE6ECE8);
const _kMuted = Color(0xFF7A8A80);
const _kDark = Color(0xFF1A1A1A);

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

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<Map<String, dynamic>?> _fetch() async {
    // Try Firestore first (real registered users).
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
    } catch (_) {
      // Fall through to fallback data below.
    }

    // Fallback: use the data passed in from the search results.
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

  List<CommunityPost> _userPosts(Map<String, dynamic>? data) {
    final uid = widget.userId;
    final repo = CommunityPostRepository.shared();
    return repo.posts.where((p) {
      final byId = p.authorId != null && p.authorId!.isNotEmpty && p.authorId == uid;
      return byId;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Widget _buildProfileBody(Map<String, dynamic>? data) {
    final name = (data?['fullName'] ?? widget.userName ?? 'User').toString();
    final role = (data?['role'] ?? widget.role ?? '').toString();
    final avatar = (data?['profileImage'] ?? widget.avatarUrl) as String?;
    final address = (data?['address'] ?? widget.address) as String?;
    final bio = (data?['bio'] ?? widget.bio) as String?;
    final posts = _userPosts(data);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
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
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _kDark,
            ),
          ),
          const SizedBox(height: 4),
          if (role.isNotEmpty)
            Text(
              role,
              style: const TextStyle(fontSize: 14, color: _kMuted),
            ),
          const SizedBox(height: 20),
          // Posts section header
          Row(
            children: [
              const Text(
                'Posts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _kDark),
              ),
              const Spacer(),
              Text(
                '${posts.length} posts',
                style: const TextStyle(fontSize: 13, color: _kMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (posts.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('No posts yet', style: TextStyle(color: _kMuted, fontSize: 14)),
              ),
            )
          else
            ...posts.map((post) => _postCard(post)),
          const SizedBox(height: 16),
          if (address != null && address.isNotEmpty)
            _row(Icons.location_on, address),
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
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _postCard(CommunityPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 16, backgroundColor: _kGreen, child: Icon(Icons.person, size: 16, color: Colors.white)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName.isNotEmpty ? post.authorName : 'User',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _kDark),
                    ),
                    if (post.authorRoleLabel != null && post.authorRoleLabel!.isNotEmpty)
                      Text(
                        post.authorRoleLabel!,
                        style: const TextStyle(fontSize: 11, color: _kMuted),
                      ),
                  ],
                ),
              ),
              Text(
                '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}',
                style: const TextStyle(fontSize: 11, color: _kMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (post.title.isNotEmpty)
            Text(
              post.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _kDark),
            ),
          if (post.content.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              post.content,
              style: const TextStyle(fontSize: 14, color: _kDark, height: 1.4),
            ),
          ],
          if (post.photoUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: post.photoUrls.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(post.photoUrls[i], width: 110, height: 110, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.thumb_up_outlined, size: 16, color: _kMuted),
              const SizedBox(width: 4),
              Text('${post.likeCount}', style: const TextStyle(fontSize: 12, color: _kMuted)),
              const SizedBox(width: 16),
              Icon(Icons.comment_outlined, size: 16, color: _kMuted),
              const SizedBox(width: 4),
              Text('${post.commentCount}', style: const TextStyle(fontSize: 12, color: _kMuted)),
            ],
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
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
