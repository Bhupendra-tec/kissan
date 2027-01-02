import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;

import '../models/community_comment.dart';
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

  /// Optional override for the comment stream (used by tests/previews).
  /// When null, the shared repository's live comment stream is used.
  final Stream<List<CommunityComment>>? commentsStream;

  const CommunityPostCard({super.key, required this.post, this.commentsStream});

  @override
  State<CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<CommunityPostCard> {
  bool _liked = false;
  late int _localLikeCount;
  late int _localCommentCount;
  final AudioPlayer _audioPlayer = AudioPlayer();

  CommunityPost get _post => widget.post;

  @override
  void initState() {
    super.initState();
    _localLikeCount = _post.likeCount;
    _localCommentCount = _post.commentCount;
    _initLiked();
  }

  @override
  void didUpdateWidget(CommunityPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reflect comment/like counts pushed remotely (e.g. another user
    // commented) onto the local optimistic counters.
    if (widget.post.commentCount != oldWidget.post.commentCount) {
      setState(() => _localCommentCount = widget.post.commentCount);
    }
    if (widget.post.likeCount != oldWidget.post.likeCount) {
      setState(() => _localLikeCount = widget.post.likeCount);
    }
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

  int get _commentCount => _localCommentCount;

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

  Future<void> _sharePost() async {
    try {
      final post = _post;
      final title = post.title.trim();
      final content = post.content.trim();
      final author = _authorName;
      final buffer = StringBuffer();
      if (title.isNotEmpty) buffer.writeln(title);
      if (content.isNotEmpty) buffer.writeln(content);
      buffer.writeln('By $author');
      final urls = post.photoUrls
          .where((u) => u.trim().isNotEmpty)
          .map((u) => u.trim())
          .toList();
      if (urls.isNotEmpty) {
        buffer.writeln();
        for (final url in urls) {
          buffer.writeln(url);
        }
      }
      final text = buffer.toString().trim();
      final files = <XFile>[];
      if (text.isEmpty && urls.isEmpty) return;
      for (final url in urls) {
        try {
          final response = await http.get(Uri.parse(url));
          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            files.add(
              XFile.fromData(
                response.bodyBytes,
                mimeType: 'image/jpeg',
                name: url.split('/').last,
              ),
            );
          }
        } catch (_) {
          // Skip undownloadable images.
        }
      }
      if (files.isNotEmpty) {
        await SharePlus.instance.share(
          ShareParams(
            files: files,
            text: text,
            subject: title.isEmpty ? null : title,
          ),
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(text: text, subject: title.isEmpty ? null : title),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Could not share: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _openCommentSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      builder: (_) => _CommunityCommentSheet(
        postId: _post.id ?? '',
        commentsStream: widget.commentsStream,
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
                    count: _commentCount,
                    onTap: _openCommentSheet,
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.share_outlined,
                    label: 'Share',
                    onTap: _sharePost,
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

/// A bottom-sheet comment thread for a post. Shows each commenter's profile
/// picture and name above their comment, with an input to post a new
/// comment. Comments are stored in Firebase.
class _CommunityCommentSheet extends StatefulWidget {
  final String postId;
  final Stream<List<CommunityComment>>? commentsStream;

  const _CommunityCommentSheet({required this.postId, this.commentsStream});

  @override
  State<_CommunityCommentSheet> createState() => _CommunityCommentSheetState();
}

class _CommunityCommentSheetState extends State<_CommunityCommentSheet> {
  final _contentCtrl = TextEditingController();
  bool _posting = false;
  String? _userAvatarUrl;
  late Stream<List<CommunityComment>> _commentsStream;

  @override
  void initState() {
    super.initState();
    _commentsStream = _resolveCommentsStream();
    _loadAvatar();
  }

  @override
  void didUpdateWidget(covariant _CommunityCommentSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId ||
        oldWidget.commentsStream != widget.commentsStream) {
      _commentsStream = _resolveCommentsStream();
    }
  }

  Stream<List<CommunityComment>> _resolveCommentsStream() {
    return widget.commentsStream ??
        CommunityPostRepository.shared().streamComments(widget.postId);
  }

  Future<void> _loadAvatar() async {
    String? uid;
    try {
      uid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return;
    }
    if (uid == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final url = doc.data()?['profileImage'] as String?;
      if (mounted && url != null && url.isNotEmpty) {
        setState(() => _userAvatarUrl = url);
      }
    } catch (_) {}
    if (!mounted) return;
    if (_userAvatarUrl != null) return;
    try {
      final photo = FirebaseAuth.instance.currentUser?.photoURL;
      if (photo != null && photo.isNotEmpty) {
        setState(() => _userAvatarUrl = photo);
      }
    } catch (_) {}
  }

  String? get _userId {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  String get _userName {
    try {
      final name = FirebaseAuth.instance.currentUser?.displayName?.trim();
      return (name != null && name.isNotEmpty) ? name : 'You';
    } catch (_) {
      return 'You';
    }
  }

  String? get _userAvatar => _userAvatarUrl;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _postComment() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty || _userId == null) return;
    setState(() => _posting = true);
    final posted = await CommunityPostRepository.shared().addComment(
      widget.postId,
      _userId!,
      _userName,
      userAvatarUrl: _userAvatar,
      content: content,
    );
    if (!mounted) return;
    setState(() => _posting = false);
    if (posted) {
      _contentCtrl.clear();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not post comment. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text(
                    'Comments',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _kCardBorder),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.42,
              child: StreamBuilder<List<CommunityComment>>(
                stream: _commentsStream,
                builder: (context, snap) {
                  if (snap.hasError) {
                    final error = snap.error;
                    debugPrint(
                      'CommunityCommentSheet: postId=${widget.postId} '
                      'error=$error',
                    );
                    if (error is FirebaseException) {
                      debugPrint(
                        'CommunityCommentSheet: firebase code=${error.code}, '
                        'message=${error.message}',
                      );
                    }
                    debugPrint(
                      'CommunityCommentSheet: stack=${snap.stackTrace}',
                    );
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Could not load comments.',
                          style: TextStyle(color: _kTextMuted, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final comments = snap.data!;
                  if (comments.isEmpty) {
                    return const Center(
                      child: Text(
                        'No comments yet',
                        style: TextStyle(color: _kTextMuted, fontSize: 14),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      return _CommentTile(
                        key: ValueKey(comment.id),
                        comment: comment,
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1, color: _kCardBorder),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  _commentAvatar(_userAvatar, _userName),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _contentCtrl,
                      enabled: !_posting,
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Write a comment...',
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onSubmitted: (_) => _postComment(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _posting ? null : _postComment,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: _posting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: _kGreen,
                              size: 20,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single comment card: author profile picture + name on top, content below.
class _CommentTile extends StatelessWidget {
  final CommunityComment comment;

  const _CommentTile({super.key, required this.comment});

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
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _commentAvatar(comment.userAvatarUrl, comment.userName),
      title: Text(
        comment.userName,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            comment.content,
            style: const TextStyle(fontSize: 14, height: 1.35),
          ),
          const SizedBox(height: 2),
          Text(
            _timeAgo(comment.createdAt),
            style: const TextStyle(fontSize: 11.5, color: _kTextMuted),
          ),
        ],
      ),
    );
  }
}

/// Author avatar for a comment: remote profile picture when available,
/// otherwise a letter avatar.
Widget _commentAvatar(String? url, String name) {
  final displayName = name.trim().isEmpty ? 'You' : name.trim();
  return CircleAvatar(
    radius: 18,
    backgroundColor: _kGreen.withValues(alpha: 0.12),
    child: Text(
      displayName.characters.first,
      style: const TextStyle(
        color: _kGreen,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    ),
  );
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
