import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../core/repositories/media_repository_impl.dart';
import '../models/community_comment.dart';
import '../models/community_post_model.dart';

/// Store for community posts — the one feed shared by every actor
/// (farmer, buyer, wholesaler, vet/expert, logistic provider), newest
/// first.
///
/// Use [CommunityPostRepository.shared] for the app-wide feed:
/// `MainNavigationScreen` passes that single instance to the feed for
/// every role, so a post made by a vet shows up for farmers too.
///
/// Persistence: in the running app (Firebase initialized in `main`),
/// posts are saved to Cloud Firestore (`community_posts` collection).
/// Post photos are uploaded to Cloudinary (via [MediaRepositoryImpl]) and
/// the resulting Cloudinary secure URLs are stored on the Firestore
/// document. The feed loads posts back via [loadFromDatabase] and
/// additionally listens to live Firestore snapshots, so new posts from
/// other users/devices appear without reopening the tab. When Firebase
/// is not available (e.g. widget tests) everything degrades gracefully
/// to the shared in-memory list and no remote call is made.
class CommunityPostRepository extends ChangeNotifier {
  static final CommunityPostRepository _shared =
      CommunityPostRepository._internal();

  CommunityPostRepository._internal()
      : _posts = [],
        _mediaRepository = MediaRepositoryImpl();

  /// The single shared feed used by the whole app, for every role.
  factory CommunityPostRepository.shared() => _shared;

  CommunityPostRepository([List<CommunityPost>? initialPosts])
      : _posts = List<CommunityPost>.of(initialPosts ?? const []),
        _mediaRepository = MediaRepositoryImpl();

  final List<CommunityPost> _posts;

  final MediaRepositoryImpl _mediaRepository;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  static int _idCounter = 0;

  /// Unique-enough id for a new post, used as its Firestore document id.
  static String newPostId() {
    _idCounter += 1;
    final random = Random().nextInt(1 << 32).toRadixString(16);
    return 'post-${DateTime.now().microsecondsSinceEpoch}-$_idCounter-$random';
  }

  /// All posts, newest first. Unmodifiable: use [addPost] / [clearPosts].
  List<CommunityPost> get posts => List<CommunityPost>.unmodifiable(_posts);

  bool get isEmpty => _posts.isEmpty;

  int get length => _posts.length;

  bool get _firebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('community_posts');

  /// Publishes [post] at the top of the shared feed immediately (so it
  /// shows for every user in this session right away) and saves it to
  /// Firestore in the background when Firebase is available. Post photos
  /// are uploaded to Cloudinary and their secure URLs are stored on the
  /// document.
  Future<void> addPost(CommunityPost post) async {
    final stored = (post.id == null || post.id!.isEmpty)
        ? post.copyWith(id: newPostId())
        : post;
    _posts.insert(0, stored);
    notifyListeners();
    await _persist(stored);
  }

  void clearPosts() {
    if (_posts.isEmpty) return;
    _posts.clear();
    notifyListeners();
  }

  /// Loads persisted posts from Firestore and keeps listening for new
  /// ones. Safe to call repeatedly and when Firebase is unavailable
  /// (widget tests, logged-out scopes): it then simply does nothing
  /// and the in-memory feed is kept.
  Future<void> loadFromDatabase() async {
    if (!_firebaseReady) return;
    try {
      _startListening();
      final snapshot = await _collection.get();
      _mergeRemote(
        snapshot.docs
            .map((doc) => CommunityPost.fromFirestoreMap(doc.data(), doc.id))
            .toList(),
      );
    } catch (_) {
      // Offline / permission hiccup: keep whatever is already in memory.
    }
  }

  void _startListening() {
    if (_subscription != null) return;
    try {
      _subscription = _collection.snapshots().listen(
        (snapshot) {
          _mergeRemote(
            snapshot.docs
                .map(
                  (doc) => CommunityPost.fromFirestoreMap(doc.data(), doc.id),
                )
                .toList(),
          );
        },
        onError: (_) {
          // Keep the last known feed; a later loadFromDatabase retries.
          _subscription = null;
        },
      );
    } catch (_) {
      _subscription = null;
    }
  }

  /// Merges database posts into the in-memory feed: database versions
  /// win for the same id, purely local posts (not yet saved) are kept,
  /// and everything is ordered newest first.
  void _mergeRemote(List<CommunityPost> remotePosts) {
    final mergedById = <String, CommunityPost>{};
    for (final post in remotePosts) {
      final key = post.id ?? 'remote-${post.createdAt.microsecondsSinceEpoch}';
      mergedById[key] = post;
    }
    for (var i = 0; i < _posts.length; i++) {
      final post = _posts[i];
      final key =
          post.id ?? 'local-$i-${post.createdAt.microsecondsSinceEpoch}';
      mergedById.putIfAbsent(key, () => post);
    }

    final merged = mergedById.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final unchanged =
        merged.length == _posts.length &&
        List<bool>.generate(
          merged.length,
          (i) => merged[i].id == _posts[i].id,
        ).every((same) => same);
    if (unchanged) return;

    _posts
      ..clear()
      ..addAll(merged);
    notifyListeners();
  }

  /// Saves [post] to Firestore. Photos are uploaded to Cloudinary and the
  /// resulting secure URLs are stored on the document. Each photo is
  /// uploaded independently: if one photo fails, previously uploaded
  /// photos are kept and the post is still saved with the URLs that
  /// succeeded. If Firestore persistence fails after photos were uploaded
  /// to Cloudinary, the uploaded Cloudinary assets are cleaned up
  /// (best effort; unsigned upload presets do not support delete, so this
  /// may not remove them, but the attempt is made rather than silently
  /// leaving orphaned assets).
  Future<void> _persist(CommunityPost post) async {
    if (!_firebaseReady || post.id == null) return;

    final photoUrls = <String>[];
    final uploadedPublicIds = <String>[];

    String? uid;
    try {
      uid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      uid = null;
    }

    if (post.photoBytes.isNotEmpty) {
      for (var i = 0; i < post.photoBytes.length; i++) {
        File? tempFile;
        try {
          tempFile = await _writeTempFile(post.photoBytes[i], i);
          final publicId = 'community_post_${post.id!}_$i';
          final url = await _mediaRepository.uploadImage(
            file: tempFile,
            folder: 'kisan/community_posts',
            publicId: publicId,
          );
          photoUrls.add(url);
          uploadedPublicIds.add(publicId);
        } catch (e) {
          // Partial failure: keep previously uploaded photos and continue
          // with the remaining ones. Log but do not abort the whole post.
          debugPrint(
            'CommunityPostRepository: photo $i upload failed: $e',
          );
        } finally {
          // Always remove the temporary file after each upload attempt.
          await tempFile?.delete();
        }
      }
    }

    final toSave = post.copyWith(
      authorId: post.authorId ?? uid,
      photoUrls: photoUrls,
    );
    final map = toSave.toFirestoreMap()
      ..['createdAt'] = Timestamp.fromDate(post.createdAt);

    try {
      await _collection.doc(post.id!).set(map);
    } catch (e) {
      // Firestore persistence failed after possible Cloudinary uploads.
      // Attempt to clean up orphaned Cloudinary assets (best effort).
      for (final publicId in uploadedPublicIds) {
        try {
          await _mediaRepository.deleteMedia(publicId: publicId);
        } catch (_) {
          // Ignore cleanup failures.
        }
      }
      rethrow;
    }
  }

  /// Writes [bytes] to a temporary file so it can be handed to
  /// [MediaRepositoryImpl.uploadImage] (which operates on [File]). The
  /// caller is responsible for deleting the returned file.
  Future<File> _writeTempFile(Uint8List bytes, int index) async {
    final tempFile = File(
      '${Directory.systemTemp.path}/'
      'community_post_${DateTime.now().millisecondsSinceEpoch}_$index.jpg',
    );
    await tempFile.writeAsBytes(bytes);
    return tempFile;
  }

  /// Persists an updated [likeCount] for [postId] to Firestore without
  /// touching any other field. No-op when Firebase is unavailable.
  bool get firebaseReady => _firebaseReady;

  /// Toggles the current user's like on [postId] and updates the
  /// persisted [likeCount] in a single Firestore transaction so the
  /// count stays consistent under concurrent likes.
  Future<void> toggleLike(String postId, String userId, bool liked) async {
    if (!_firebaseReady || postId.isEmpty) return;
    try {
      final postRef = _collection.doc(postId);
      final likeRef = postRef.collection('likes').doc(userId);
      int? updatedCount;
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(postRef);
        if (!snap.exists) return;
        final current = (snap.data()?['likeCount'] as num?)?.toInt() ?? 0;
        updatedCount = liked ? current + 1 : (current > 0 ? current - 1 : 0);
        if (liked) {
          tx.set(likeRef, {'userId': userId});
        } else {
          tx.delete(likeRef);
        }
        tx.update(postRef, {'likeCount': updatedCount});
      });
      if (updatedCount != null) {
        _updateLocalLikeCount(postId, updatedCount!);
      }    } catch (_) {
      // Best effort; local UI still updates.
    }
  }

  /// Updates the in-memory post's [likeCount] for [postId] and notifies
  /// listeners so the feed reflects the change spontaneously.
  void _updateLocalLikeCount(String postId, int updatedCount) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(likeCount: updatedCount);
    notifyListeners();
  }

  /// Whether [userId] has liked [postId] (from Firestore).
  Future<bool> isLiked(String postId, String userId) async {
    if (!_firebaseReady || postId.isEmpty || userId.isEmpty) return false;
    try {
      final doc = await _collection.doc(postId).collection('likes').doc(userId).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  /// A live stream of comments for [postId], newest first.
  Stream<List<CommunityComment>> streamComments(String postId) {
    if (!_firebaseReady) {
      return const Stream.empty();
    }
    return _collection
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => CommunityComment.fromFirestoreMap(doc.data(), doc.id),
              )
              .toList(),
        );
  }

  /// Adds [content] as a comment on [postId] by [userId], persisted in a
  /// single Firestore transaction that also increments the post's
  /// [commentCount]. Updates the in-memory post and notifies listeners so
  /// the feed reflects the new count. No-op when Firebase is unavailable.
  Future<void> addComment(
    String postId,
    String userId,
    String userName, {
    String? userAvatarUrl,
    required String content,
  }) async {
    if (!_firebaseReady ||
        postId.isEmpty ||
        userId.isEmpty ||
        content.trim().isEmpty) {
      return;
    }
    try {
      final postRef = _collection.doc(postId);
      final commentRef = postRef.collection('comments').doc();
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(postRef);
        if (!snap.exists) return;
        final current = (snap.data()?['commentCount'] as num?)?.toInt() ?? 0;
        tx.set(
          commentRef,
          CommunityComment(
            id: commentRef.id,
            postId: postId,
            userId: userId,
            userName: userName,
            userAvatarUrl: userAvatarUrl,
            content: content.trim(),
            createdAt: DateTime.now(),
          ).toFirestoreMap(),
        );
        tx.update(postRef, {'commentCount': current + 1});
      });
      _incrementLocalCommentCount(postId);
    } catch (_) {
      // Best effort; local UI still updates optimistically.
    }
  }

  /// Increments the in-memory post's [commentCount] for [postId] and
  /// notifies listeners so the feed reflects the change spontaneously.
  void _incrementLocalCommentCount(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(commentCount: _posts[index].commentCount + 1);
    notifyListeners();
  }
}
