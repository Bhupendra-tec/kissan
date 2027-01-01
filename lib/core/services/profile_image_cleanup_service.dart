import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Deletes superseded Cloudinary assets through the trusted backend.
///
/// The Cloudinary API secret never reaches the client. The backend verifies
/// the Firebase ID token, checks that the public ID belongs to the caller,
/// and performs the authenticated Cloudinary destroy call server-side.
abstract class ProfileImageDeleter {
  Future<bool> deleteAsset(String publicId);
}

class ProfileImageCleanupService implements ProfileImageDeleter {
  final http.Client _httpClient;
  final FirebaseAuth _auth;

  ProfileImageCleanupService({
    http.Client? httpClient,
    FirebaseAuth? auth,
  })  : _httpClient = httpClient ?? http.Client(),
        _auth = auth ?? FirebaseAuth.instance;

  /// Deletes [publicId]. Returns true when Cloudinary confirms the asset is
  /// gone (including when it was already deleted). Returns false when the
  /// request could not be authorized or completed; callers should retry.
  Future<bool> deleteAsset(String publicId) async {
    if (publicId.isEmpty) return true;

    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('[ProfileImageCleanup] skipped=no-authenticated-user publicId=$publicId');
      return false;
    }

    try {
      final idToken = await user.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        debugPrint('[ProfileImageCleanup] failed=no-id-token publicId=$publicId');
        return false;
      }

      final response = await _httpClient
          .post(
            ApiConfig.profileDeleteImageUri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({'publicId': publicId}),
          )
          .timeout(const Duration(seconds: 20));

      final success = response.statusCode == 200 || response.statusCode == 204;

      debugPrint(
        '[ProfileImageCleanup] ${success ? 'SUCCESS' : 'FAILED'} '
        'statusCode=${response.statusCode} publicId=$publicId body=${response.body}',
      );
      return success;
    } catch (error) {
      debugPrint('[ProfileImageCleanup] FAILED publicId=$publicId error=$error');
      return false;
    }
  }
}