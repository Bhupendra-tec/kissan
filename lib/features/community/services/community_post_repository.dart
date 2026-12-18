import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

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
/// posts are also saved to Cloud Firestore (`community_posts`
/// collection, photos in Firebase Storage referenced by URL, with a
/// base64 fallback inside the document) and loaded back via
/// [loadFromDatabase], which the feed calls when it opens. The feed
/// additionally listens to live Firestore snapshots, so new posts from
/// other users/devices appear without reopening the tab. When Firebase
/// is not available (e.g. widget tests) everything degrades gracefully
/// to the shared in-memory list and no remote call is made.
class CommunityPostRepository extends ChangeNotifier {
  static final CommunityPostRepository _shared =
      CommunityPostRepository._internal();

  CommunityPostRepository._internal() : _posts = [];

  /// The single shared feed used by the whole app, for every role.
  factory CommunityPostRepository.shared() => _shared;

  CommunityPostRepository([List<CommunityPost>? initialPosts])
    : _posts = List<CommunityPost>.of(initialPosts ?? const []);

  final List<CommunityPost> _posts;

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
  /// the database in the background when Firebase is available.
  void addPost(CommunityPost post) {
    final stored = (post.id == null || post.id!.isEmpty)
        ? post.copyWith(id: newPostId())
        : post;
    _posts.insert(0, stored);
    notifyListeners();
    unawaited(_persist(stored));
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

  /// Saves [post] to Firestore. Photos go to Firebase Storage first
  /// (download URLs stored on the document); if that fails they fall
  /// back to base64 inside the document, within Firestore's 1 MiB
  /// document limit. Any failure leaves the post local-only rather
  /// than surfacing an error in the feed.
  Future<void> _persist(CommunityPost post) async {
    if (!_firebaseReady || post.id == null) return;
    try {
      String? uid;
      try {
        uid = FirebaseAuth.instance.currentUser?.uid;
      } catch (_) {
        uid = null;
      }

      var photoUrls = <String>[];
      if (post.photoBytes.isNotEmpty) {
        try {
          photoUrls = await _uploadPhotos(post.id!, post.photoBytes);
        } catch (_) {
          photoUrls = [];
        }
      }

      final photoBase64 = photoUrls.isEmpty
          ? _encodePhotosWithinBudget(post.photoBytes)
          : <String>[];

      final toSave = post.copyWith(
        authorId: post.authorId ?? uid,
        photoUrls: photoUrls.isEmpty ? post.photoUrls : photoUrls,
      );
      final map = toSave.toFirestoreMap(photoBase64: photoBase64)
        ..['createdAt'] = Timestamp.fromDate(post.createdAt);

      await _collection.doc(post.id).set(map);
    } catch (_) {
      // Local copy stays in the feed for this session.
    }
  }

  Future<List<String>> _uploadPhotos(
    String postId,
    List<Uint8List> photos,
  ) async {
    final storage = FirebaseStorage.instance;
    final urls = <String>[];
    for (var i = 0; i < photos.length; i++) {
      final ref = storage.ref().child('community_posts/$postId/photo_$i.jpg');
      final snapshot = await ref.putData(
        photos[i],
        SettableMetadata(contentType: 'image/jpeg'),
      );
      urls.add(await snapshot.ref.getDownloadURL());
    }
    return urls;
  }

  /// Base64-encodes photos until the Firestore document budget
  /// (~800k chars, safely under the 1 MiB limit including metadata)
  /// is exhausted; remaining photos stay local-only.
  List<String> _encodePhotosWithinBudget(List<Uint8List> photos) {
    const budgetChars = 800000;
    final encoded = <String>[];
    var total = 0;
    for (final bytes in photos) {
      final value = base64Encode(bytes);
      if (total + value.length > budgetChars) break;
      encoded.add(value);
      total += value.length;
    }
    return encoded;
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    super.dispose();
  }
}
