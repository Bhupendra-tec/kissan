import 'dart:async';

import 'package:flutter/material.dart';

import '../models/community_post_model.dart';
import '../services/community_post_repository.dart';
import '../widgets/community_post_card.dart';
import '../widgets/community_user_search.dart';
import '../widgets/create_post_card.dart';

const _kGreen = Color(0xFF15963F);
const _kBlue = Color(0xFF1877F2);

/// Community feed, shared by every role (farmer, buyer, wholesaler,
/// vet/expert, logistic provider) via `MainNavigationScreen`: it is one
/// Facebook-style feed for all actors, so a post made by a vet appears
/// in a farmer's (and everyone else's) feed too.
///
/// Only KYC-verified users may post: when [isKycVerified] is false,
/// tapping "Create post" does not open the composer and instead shows a
/// "Your KYC has not been verified" notification — unverified users can
/// still browse and read every post in the feed.
///
/// Posts come from [postRepository] when supplied; otherwise from the
/// app-wide [CommunityPostRepository.shared] store, which persists
/// posts to Firestore/Storage and loads them back (see that class), so
/// they remain after logout/login. Passing [initialPosts] instead
/// shows exactly those posts in a feed-local list.
class CommunityFeedScreen extends StatefulWidget {
  final String? userName;
  final String? userRoleLabel;

  /// Whether the current user's KYC has been verified. Defaults to false
  /// so posting stays blocked until a verified status is passed in.
  final bool isKycVerified;

  /// Optional store for posts. When provided, new posts are added to it
  /// and the feed rebuilds whenever it changes. When omitted (and no
  /// [initialPosts] are given) the shared store is used.
  final CommunityPostRepository? postRepository;

  /// Posts to show in a feed-local list, instead of the shared store.
  final List<CommunityPost>? initialPosts;

  const CommunityFeedScreen({
    super.key,
    this.userName,
    this.userRoleLabel,
    this.isKycVerified = false,
    this.postRepository,
    this.initialPosts,
  });

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  bool _showComposer = false;

  /// Feed-local posts, used only with [CommunityFeedScreen.initialPosts].
  late List<CommunityPost> _posts = List<CommunityPost>.of(
    widget.initialPosts ?? const [],
  );

  CommunityPostRepository? _repository;

  List<CommunityPost> get _visiblePosts => _repository?.posts ?? _posts;

  static CommunityPostRepository? _repositoryFor(CommunityFeedScreen widget) =>
      widget.postRepository ??
      (widget.initialPosts != null ? null : CommunityPostRepository.shared());

  void _attachRepository(CommunityPostRepository? repository) {
    if (repository == null) return;
    repository.addListener(_onRepositoryChanged);
    // Pull the persisted feed (and subscribe to live updates) when the
    // feed opens; a no-op without Firebase, e.g. in widget tests.
    unawaited(repository.loadFromDatabase());
  }

  @override
  void initState() {
    super.initState();
    _repository = _repositoryFor(widget);
    _attachRepository(_repository);
  }

  @override
  void didUpdateWidget(CommunityFeedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newRepository = _repositoryFor(widget);
    if (newRepository != _repository) {
      _repository?.removeListener(_onRepositoryChanged);
      _repository = newRepository;
      if (newRepository == null) {
        _posts = List<CommunityPost>.of(widget.initialPosts ?? const []);
      } else {
        _attachRepository(newRepository);
      }
    }
  }

  @override
  void dispose() {
    _repository?.removeListener(_onRepositoryChanged);
    super.dispose();
  }

  void _onRepositoryChanged() {
    if (mounted) setState(() {});
  }

  void _onCreatePostPressed() {
    if (!widget.isKycVerified) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Your KYC has not been verified'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    setState(() => _showComposer = true);
  }

  void _handlePost(CommunityPost post) {
    // Defence in depth: the composer is only opened for verified users,
    // but never publish for an unverified one even if it somehow shows.
    if (!widget.isKycVerified) {
      setState(() => _showComposer = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Your KYC has not been verified'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    if (post.isEmptyPost) {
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

    final published = post.copyWith(
      id: post.id ?? CommunityPostRepository.newPostId(),
      authorName: post.authorName.trim().isEmpty
          ? (widget.userName ?? 'You')
          : post.authorName,
      authorRoleLabel: post.authorRoleLabel ?? widget.userRoleLabel,
    );

    setState(() => _showComposer = false);

    final repository = _repository;
    if (repository != null) {
      unawaited(
        repository.addPost(published).then((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Post created successfully'),
                backgroundColor: _kGreen,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }).catchError((error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Failed to save post: $error'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        }),
      );
    } else {
      setState(() => _posts.insert(0, published));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Post created successfully'),
            backgroundColor: _kGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 75, color: _kGreen),
          SizedBox(height: 18),
          Text(
            'Community',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Connect with the Kissan community',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posts = _visiblePosts;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Community',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _onCreatePostPressed,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Create post'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const CommunityUserSearch(),
              const SizedBox(height: 12),
              Expanded(
                child: posts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 12, bottom: 16),
                        itemCount: posts.length,
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == posts.length - 1 ? 0 : 12,
                            ),
                            child: CommunityPostCard(
                              key: ValueKey(
                                post.id ??
                                    '${post.createdAt.microsecondsSinceEpoch}-$index',
                              ),
                              post: post,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        if (_showComposer)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => _showComposer = false),
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: GestureDetector(
                      onTap: () {},
                      child: CreatePostCard(
                        userName: widget.userName ?? 'You',
                        userRoleLabel: widget.userRoleLabel,
                        onClose: () => setState(() => _showComposer = false),
                        onPost: _handlePost,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
