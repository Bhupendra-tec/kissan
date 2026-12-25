import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/community_post_model.dart';
import '../services/community_post_repository.dart';

const _kGreen = Color(0xFF15963F);
const _kBlue = Color(0xFF1877F2);
const _kTextMuted = Color(0xFF7A8A80);
const _kCardBorder = Color(0xFFE6ECE8);
const _kMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Facebook-style card for a single [CommunityPost] in the feed:
/// author header (avatar, name, role, time), title, content, photos in
/// the familiar Facebook mosaics, then a Like / Comment / Share row.
///
/// Multiple photos follow Facebook's layout:
/// 1 photo  -> one wide image
/// 2 photos -> two side by side
/// 3 photos -> one large on the left, two stacked on the right
/// 4 photos -> 2x2 grid
/// 5+       -> 2x2 grid with a "+N" overlay on the last cell
/// Tapping any photo opens it full-screen (swipeable).
class CommunityPostCard extends StatefulWidget {
  final CommunityPost post;

  const CommunityPostCard({super.key, required this.post});

  @override
  State<CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<CommunityPostCard> {
  bool _liked = false;
  late int _localLikeCount;
  final AudioPlayer _audioPlayer = AudioPlayer();

  CommunityPost get _post => widget.post;

  @override
  void initState() {
    super.initState();
    _localLikeCount = _post.likeCount;
    _initLiked();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _initLiked() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final id = _post.id;
      if (id == null || id.isEmpty) return;
      final liked = await CommunityPostRepository.shared().isLiked(id, uid);
      if (mounted) setState(() => _liked = liked);
    } catch (_) {
      // Firebase unavailable (e.g. widget tests): keep default.
    }
  }

  String get _authorName =>
      _post.authorName.trim().isEmpty ? 'You' : _post.authorName.trim();

  int get _likeCount => _localLikeCount;

  void _toggleLike() {
    _audioPlayer.stop();
    _audioPlayer
        .play(AssetSource('audio/audiocutter_facebook-like-sound-effect2.mp3'))
        .catchError((e) => debugPrint('Like sound error: $e'));
    final wasLiked = _liked;
    setState(() {
      _liked = !wasLiked;
      _localLikeCount += wasLiked ? -1 : 1;
    });
    final id = _post.id;
    String? uid;
    try {
      uid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      uid = null;
    }
    if (id != null && id.isNotEmpty && uid != null) {
      CommunityPostRepository.shared().toggleLike(id, uid, !wasLiked);
    }
  }

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label are not available yet'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openPhotoViewer(int index) {
    showDialog<void>(
      context: context,
      builder: (_) => _PhotoViewer(
        photoCount: _post.photoCount,
        imageBuilder: _photoAt,
        initialIndex: index,
      ),
    );
  }

  /// Builds the photo at [index]: hosted ([CommunityPost.photoUrls],
  /// loaded from the database) first, then in-memory bytes.
  Widget _photoAt(int index, BoxFit fit) {
    final post = _post;
    if (index < post.photoUrls.length) {
      return Image.network(
        post.photoUrls[index],
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _photoPlaceholder(),
      );
    }
    return Image.memory(
      post.photoBytes[index - post.photoUrls.length],
      fit: fit,
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      color: const Color(0xFFE9EDEA),
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        color: _kTextMuted,
        size: 32,
      ),
    );
  }

  static String _timeAgo(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${createdAt.day} ${_kMonths[createdAt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    final title = post.title.trim();
    final content = post.content.trim();
    final role = post.authorRoleLabel?.trim() ?? '';
    final subtitle = role.isEmpty
        ? _timeAgo(post.createdAt)
        : '$role • ${_timeAgo(post.createdAt)}';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      shadowColor: Colors.black12,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _kCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: _kGreen.withValues(alpha: 0.12),
                  child: Text(
                    _authorName.isNotEmpty ? _authorName.characters.first : '?',
                    style: const TextStyle(
                      color: _kGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: _kBlue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _kTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (title.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.25,
                ),
              ),
            ],
            if (content.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                content,
                style: const TextStyle(fontSize: 14.5, height: 1.35),
              ),
            ],
            if (post.photoCount > 0) ...[
              const SizedBox(height: 10),
              _PhotoGrid(
                photoCount: post.photoCount,
                imageBuilder: _photoAt,
                onTapPhoto: _openPhotoViewer,
              ),
            ],
            const SizedBox(height: 8),
            const Divider(height: 1, color: _kCardBorder),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: _liked
                        ? Icons.thumb_up_rounded
                        : Icons.thumb_up_outlined,
                    label: 'Like',
                    count: _likeCount,
                    active: _liked,
                    onTap: _toggleLike,
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Comment',
                    onTap: () => _showComingSoon('Comments'),
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.share_outlined,
                    label: 'Share',
                    onTap: () => _showComingSoon('Sharing'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.count = 0,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? _kBlue : _kTextMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 5),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? _kBlue : _kTextMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Facebook-style photo mosaic for a post's images.
class _PhotoGrid extends StatelessWidget {
  final int photoCount;
  final Widget Function(int index, BoxFit fit) imageBuilder;
  final ValueChanged<int> onTapPhoto;

  const _PhotoGrid({
    required this.photoCount,
    required this.imageBuilder,
    required this.onTapPhoto,
  });

  Widget _photo(int index, {String? overlay}) {
    return InkWell(
      onTap: () => onTapPhoto(index),
      child: Stack(
        fit: StackFit.expand,
        children: [
          imageBuilder(index, BoxFit.cover),
          if (overlay != null)
            Container(
              color: Colors.black54,
              alignment: Alignment.center,
              child: Text(
                overlay,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = photoCount;
    const gap = 4.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final Widget mosaic;
        if (count == 1) {
          mosaic = AspectRatio(aspectRatio: 16 / 10, child: _photo(0));
        } else if (count == 2) {
          mosaic = SizedBox(
            height: width * 0.42,
            child: Row(
              children: [
                Expanded(child: _photo(0)),
                const SizedBox(width: gap),
                Expanded(child: _photo(1)),
              ],
            ),
          );
        } else if (count == 3) {
          mosaic = SizedBox(
            height: width * 0.56,
            child: Row(
              children: [
                Expanded(child: _photo(0)),
                const SizedBox(width: gap),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: _photo(1)),
                      const SizedBox(height: gap),
                      Expanded(child: _photo(2)),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          final overflow = count > 4 ? '+${count - 4}' : null;
          mosaic = SizedBox(
            height: width * 0.62,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: _photo(0)),
                      const SizedBox(width: gap),
                      Expanded(child: _photo(1)),
                    ],
                  ),
                ),
                const SizedBox(height: gap),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: _photo(2)),
                      const SizedBox(width: gap),
                      Expanded(child: _photo(3, overlay: overflow)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return ClipRRect(borderRadius: BorderRadius.circular(8), child: mosaic);
      },
    );
  }
}

/// Full-screen, swipeable photo viewer opened from a post's mosaic.
class _PhotoViewer extends StatefulWidget {
  final int photoCount;
  final Widget Function(int index, BoxFit fit) imageBuilder;
  final int initialIndex;

  const _PhotoViewer({
    required this.photoCount,
    required this.imageBuilder,
    required this.initialIndex,
  });

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.photoCount,
            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: Center(
                  child: widget.imageBuilder(index, BoxFit.contain),
                ),
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                tooltip: 'Close',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
