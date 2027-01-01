import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/community_post_repository.dart';
import '../models/community_post_model.dart';

const _kGreen = Color(0xFF15963F);
const _kCard = Color(0xFFFFFFFF);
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

  @override
  void initState() {
    super.initState();
    _future = _fetch();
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

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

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
                children: posts.map((p) => _postCard(p)).toList(),
              ),
            ),
          const SizedBox(height: 24),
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
                    Text(post.authorName.isNotEmpty ? post.authorName : 'User', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _kDark)),
                    if (post.authorRoleLabel != null && post.authorRoleLabel!.isNotEmpty)
                      Text(post.authorRoleLabel!, style: const TextStyle(fontSize: 11, color: _kMuted)),
                  ],
                ),
              ),
              Text(_fmtDate(post.createdAt), style: const TextStyle(fontSize: 11, color: _kMuted)),
            ],
          ),
          if (post.title.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(post.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _kDark)),
          ],
          if (post.content.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(post.content, style: const TextStyle(fontSize: 14, color: _kDark, height: 1.4)),
          ],
          if (post.photoUrls.isNotEmpty || post.photoBytes.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: post.photoUrls.length + post.photoBytes.length,
                itemBuilder: (_, i) {
                  Widget img;
                  if (i < post.photoUrls.length) {
                    img = Image.network(post.photoUrls[i], width: 110, height: 110, fit: BoxFit.cover);
                  } else {
                    final b = post.photoBytes[i - post.photoUrls.length];
                    img = Image.memory(b, width: 110, height: 110, fit: BoxFit.cover);
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(borderRadius: BorderRadius.circular(8), child: img),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.thumb_up_outlined, size: 16, color: _kMuted),
              const SizedBox(width: 4),
              Text('${post.likeCount}', style: const TextStyle(fontSize: 12, color: _kMuted)),
              const SizedBox(width: 16),
              const Icon(Icons.comment_outlined, size: 16, color: _kMuted),
              const SizedBox(width: 4),
              Text('${post.commentCount}', style: const TextStyle(fontSize: 12, color: _kMuted)),
            ],
          ),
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
