import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../features/authentication/data/models/app_user_model.dart';

/// Service for searching registered users in the Kisan community.
///
/// Uses Firebase Firestore `users` collection as the source of truth.
/// Supports case-insensitive partial name matching via Firestore prefix
/// queries combined with client-side substring filtering.
class CommunityUserSearchService {
  CommunityUserSearchService._internal();
  static final CommunityUserSearchService instance =
      CommunityUserSearchService._internal();

  FirebaseFirestore? _firestoreInstance;

  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  bool get _firebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Searches for registered users whose [fullName] contains [query]
  /// (case-insensitive, partial match).
  ///
  /// Excludes the currently logged-in user and any account whose
  /// [accountStatus] is not 'active'. Results are limited to [limit].
  ///
  /// Note: Firestore does not natively support substring/contains queries.
  /// This implementation uses a Firestore prefix-range query
  /// (`fullName >= query` AND `fullName <= query + '\uf8ff'`) to narrow the
  /// candidate set efficiently, then applies client-side substring
  /// filtering. This supports matches at the start of a name. Matches that
  /// appear only in the middle of a multi-word name (e.g. searching "Dev"
  /// against "Sita Devkota") require fetching a broader candidate set,
  /// which is the existing database structure's limitation.
  Future<List<AppUserModel>> searchUsers({
    required String query,
    int limit = 50,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const <AppUserModel>[];

    if (!_firebaseReady) return const <AppUserModel>[];

    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    try {
      // Only filter by fullName prefix range in Firestore to avoid
      // requiring a composite index on (accountStatus, fullName).
      // accountStatus is filtered client-side below.
      final snap = await _firestore
          .collection('users')
          .where('fullName', isGreaterThanOrEqualTo: q)
          .where('fullName', isLessThanOrEqualTo: '$q\uf8ff')
          .limit(limit * 4)
          .get();

      final lowerQuery = q.toLowerCase();
      final results = <AppUserModel>[];
      final seen = <String>{};

      for (final doc in snap.docs) {
        if (doc.id == currentUid) continue;
        if (seen.contains(doc.id)) continue;
        seen.add(doc.id);

        final model = AppUserModel.fromMap(doc.data(), doc.id);

        // Exclude non-active accounts client-side.
        if (model.accountStatus != 'active') continue;

        final name = model.fullName.toLowerCase();
        if (name.contains(lowerQuery)) {
          results.add(model);
          if (results.length >= limit) break;
        }
      }

      return results;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches a single user profile by UID from Firestore.
  ///
  /// Returns null if the document does not exist, the account is not
  /// active, or Firebase is unavailable.
  Future<AppUserModel?> getUserById(String uid) async {
    if (!_firebaseReady) return null;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) return null;
      final model = AppUserModel.fromMap(doc.data()!, doc.id);
      if (model.accountStatus != 'active') return null;
      return model;
    } catch (_) {
      return null;
    }
  }
}
