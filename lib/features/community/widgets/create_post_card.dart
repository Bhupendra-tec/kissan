import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/community_post_model.dart';

const _kGreen = Color(0xFF15963F);
const _kTextMuted = Color(0xFF7A8A80);
const _kCardBorder = Color(0xFFE6ECE8);

/// Facebook-style "create post" popup card shown over the community feed.
///
/// Collects a title, content and optional photos. Pressing the green
/// Post button (at the bottom of the card) hands the entered [CommunityPost]
/// to [onPost]; the surrounding screen is responsible for dismissing the
/// card and confirming to the user.
class CreatePostCard extends StatefulWidget {
  final VoidCallback onClose;
  final ValueChanged<CommunityPost> onPost;
  final String userName;
  final String? userRoleLabel;

  const CreatePostCard({
    super.key,
    required this.onClose,
    required this.onPost,
    this.userName = 'You',
    this.userRoleLabel,
  });

  @override
  State<CreatePostCard> createState() => _CreatePostCardState();
}

class _CreatePostCardState extends State<CreatePostCard> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final List<Uint8List> _photoBytes = [];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    if (_photoBytes.length >= 5) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Maximum 5 photos allowed per post'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    try {
      // Cap size/quality so uploaded photos stay a sensible size for
      // Firebase Storage / Firestore.
      final picked = await ImagePicker().pickMultiImage(
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked.isEmpty || !mounted) return;

      final remainingSlots = 5 - _photoBytes.length;
      if (picked.length > remainingSlots) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Only $remainingSlots photo(s) added. Maximum 5 photos allowed per post.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }

      final allowedFiles = picked.take(remainingSlots);
      final bytes = <Uint8List>[];
      for (final file in allowedFiles) {
        bytes.add(await file.readAsBytes());
      }
      if (!mounted) return;
      setState(() => _photoBytes.addAll(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not add photos')));
    }
  }

  void _handlePost() {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty && content.isEmpty && _photoBytes.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please add a title, content, or photos first'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    widget.onPost(
      CommunityPost(
        authorName: widget.userName,
        authorRoleLabel: widget.userRoleLabel,
        title: title,
        content: content,
        photoBytes: List.unmodifiable(_photoBytes),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Create post',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const Divider(height: 1, color: _kCardBorder),
              const SizedBox(height: 14),
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: _kGreen.withValues(alpha: 0.12),
                    child: Text(
                      widget.userName.isNotEmpty
                          ? widget.userName.characters.first
                          : '?',
                      style: const TextStyle(
                        color: _kGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.userRoleLabel != null &&
                            widget.userRoleLabel!.isNotEmpty)
                          Text(
                            widget.userRoleLabel!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _kTextMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  hintText: 'Title',
                  prefixIcon: const Icon(Icons.title_rounded),
                  filled: true,
                  fillColor: const Color(0xFFF5F7F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _kCardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _kCardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _contentCtrl,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "What's on your mind?",
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: const Color(0xFFF5F7F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _kCardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _kCardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickPhotos,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _kCardBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: _kGreen,
                        size: 22,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Add photos',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_photoBytes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _photoBytes.length; i++)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              _photoBytes[i],
                              width: 84,
                              height: 84,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: Material(
                              color: Colors.black54,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () =>
                                    setState(() => _photoBytes.removeAt(i)),
                                child: const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _handlePost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Post',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
