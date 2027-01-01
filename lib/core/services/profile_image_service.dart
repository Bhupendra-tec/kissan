import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../repositories/media_repository.dart';
import '../repositories/media_repository_impl.dart';
import '../services/cloudinary_service.dart';
import 'profile_image_cleanup_service.dart';
import 'profile_image_store.dart';

/// Orchestrates profile picture uploads to Cloudinary and persists the
/// resulting URL and asset metadata in the authenticated user's Firestore
/// document.
///
/// Unsigned Cloudinary uploads cannot overwrite an existing asset: Cloudinary
/// forces `overwrite=false` for unsigned requests. Profile pictures therefore
/// use a unique public ID per upload (`profile_<uid>_<timestamp>_<random>`)
/// and the previous asset is deleted through a trusted backend that performs
/// the authenticated Cloudinary destroy call.
///
/// The Firestore update only runs after a successful Cloudinary upload, so the
/// previous working profile picture remains active if either step fails.
class ProfileImageService {
  static const String _folder = 'kisan/profile_pictures';
  static const String _activePublicIdField = 'profileImagePublicId';
  static const String _previousPublicIdField = 'previousProfileImagePublicId';

  final MediaRepository _mediaRepository;
  final ProfileImageStore _store;
  final ProfileImageDeleter _cleanup;

  ProfileImageService({
    MediaRepository? mediaRepository,
    FirebaseFirestore? firestore,
    ProfileImageStore? store,
    ProfileImageDeleter? cleanup,
  })  : _mediaRepository = mediaRepository ?? MediaRepositoryImpl(),
        _store = store ?? FirestoreProfileImageStore(firestore: firestore),
        _cleanup = cleanup ?? ProfileImageCleanupService();

  /// Uploads [file] to Cloudinary with a unique public ID, saves the new
  /// secure URL and asset metadata in `users/$uid`, then asks the backend to
  /// delete the previous Cloudinary asset.
  ///
  /// Returns the Cloudinary secure URL on success. Throws if the upload or the
  /// Firestore update fails. Never saves an existing/empty image URL as a new
  /// profile picture.
  Future<String> uploadAndSaveProfileImage(File file, String uid) async {
    final selectedFileName = _fileName(file.path);
    final selectedFileSize = await file.length();
    debugPrint(
      '[ProfileImageService] upload START uid=$uid selectedFileName=$selectedFileName '
      'selectedFileSize=$selectedFileSize folder=$_folder '
      'strategy=unique_public_id unsigned_overwrite=disabled',
    );

    if (!await file.exists()) {
      final message = 'Selected image file does not exist: ${file.path}';
      debugPrint('[ProfileImageService] upload FAILED uid=$uid error=$message');
      throw CloudinaryUploadException(message);
    }

    final current = await _store.readProfile(uid);
    final activePublicId = _stringOrNull(current?[_activePublicIdField]) ??
        _legacyPublicId(current?['profileImageUrl'] ?? current?['profileImage']);
    final pendingPublicId = _stringOrNull(current?[_previousPublicIdField]);

    if (pendingPublicId != null && pendingPublicId != activePublicId) {
      await _cleanupPending(uid, pendingPublicId);
    }

    final requestedPublicId = buildUniqueProfilePublicId(uid);
    debugPrint(
      '[ProfileImageService] upload REQUEST uid=$uid '
      'publicId=$requestedPublicId folder=$_folder overwrite=disabled-unsigned',
    );

    final result = await _mediaRepository.uploadImageResult(
      file: file,
      folder: _folder,
      publicId: requestedPublicId,
    );

    if (result.secureUrl.isEmpty || result.publicId.isEmpty) {
      const message =
          'Cloudinary returned an empty secure_url or public_id; aborting Firestore save';
      debugPrint('[ProfileImageService] upload FAILED uid=$uid error=$message');
      throw CloudinaryUploadException(message);
    }

    if (result.existing == true) {
      debugPrint(
        '[ProfileImageService] upload FAILED uid=$uid existing=true '
        'publicId=${result.publicId} version=${result.version} '
        'bytes=${result.bytes} etag=${result.etag} secureUrl=${result.secureUrl}',
      );
      throw CloudinaryUploadException(
        'Cloudinary returned an existing asset instead of a new upload',
      );
    }

    if (activePublicId != null && result.publicId == activePublicId) {
      debugPrint(
        '[ProfileImageService] upload FAILED uid=$uid returned active publicId=$activePublicId',
      );
      throw CloudinaryUploadException(
        'Cloudinary returned the previous profile asset; refusing to save it',
      );
    }

    debugPrint(
      '[ProfileImageService] Cloudinary upload RESULT uid=$uid '
      'publicId=${result.publicId} requestedPublicId=$requestedPublicId '
      'existing=${result.existing?.toString() ?? 'null'} '
      'version=${result.version?.toString() ?? 'null'} '
      'bytes=${result.bytes} uploadedBytes=${result.uploadedBytes} '
      'etag=${result.etag ?? 'null'} assetId=${result.assetId ?? 'null'} '
      'displayName=${result.displayName ?? 'null'} format=${result.format} '
      'originalFilename=${result.originalFilename ?? 'null'} '
      'secureUrl=${result.secureUrl}',
    );

    final update = <String, dynamic>{
      'profileImage': result.secureUrl,
      'profileImageUrl': result.secureUrl,
      _activePublicIdField: result.publicId,
      'profileImageAssetId': result.assetId,
      'profileImageVersion': result.version?.toString(),
      'profileImageEtag': result.etag,
      'profileImageBytes': result.bytes,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    update[_previousPublicIdField] = activePublicId ?? FieldValue.delete();

    try {
      await _store.saveProfileImage(uid, update);
      debugPrint(
        '[ProfileImageService] Firestore save SUCCESS uid=$uid '
        'profileImageUrl=${result.secureUrl} publicId=${result.publicId}',
      );
    } catch (firestoreError) {
      debugPrint(
        '[ProfileImageService] Firestore save FAILED uid=$uid error=$firestoreError',
      );
      await _cleanup.deleteAsset(result.publicId);
      throw Exception(
        'Profile picture uploaded to Cloudinary but failed to save to Firestore: $firestoreError',
      );
    }

    if (activePublicId != null && activePublicId != result.publicId) {
      final deleted = await _cleanup.deleteAsset(activePublicId);
      if (deleted) {
        await _clearPreviousPublicId(uid);
        debugPrint(
          '[ProfileImageService] old profile asset deleted uid=$uid publicId=$activePublicId',
        );
      } else {
        debugPrint(
          '[ProfileImageService] WARNING old profile asset not deleted '
          'uid=$uid publicId=$activePublicId; kept as previous for retry',
        );
      }
    } else if (activePublicId == null) {
      debugPrint(
        '[ProfileImageService] WARNING no previous Cloudinary public id; '
        'old asset could not be deleted automatically uid=$uid',
      );
    }

    debugPrint(
      '[ProfileImageService] upload SUCCESS uid=$uid publicId=${result.publicId} '
      'secureUrl=${result.secureUrl}',
    );
    return result.secureUrl;
  }

  /// Generates an unpredictable public ID so Cloudinary cannot return the
  /// previous asset. The folder still keeps all profile pictures organized.
  static String buildUniqueProfilePublicId(String uid) {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final random = Random.secure().nextInt(1000000).toString().padLeft(6, '0');
    return 'profile_${uid}_${timestamp}_$random';
  }

  Future<void> _cleanupPending(String uid, String publicId) async {
    final deleted = await _cleanup.deleteAsset(publicId);
    if (deleted) {
      await _clearPreviousPublicId(uid);
      debugPrint(
        '[ProfileImageService] previous pending asset deleted '
        'uid=$uid publicId=$publicId',
      );
    } else {
      debugPrint(
        '[ProfileImageService] WARNING previous pending asset not deleted '
        'uid=$uid publicId=$publicId; will retry',
      );
    }
  }

  Future<void> _clearPreviousPublicId(String uid) async {
    try {
      await _store.clearPreviousPublicId(uid);
    } catch (error) {
      debugPrint(
        '[ProfileImageService] WARNING could not clear previousProfileImagePublicId '
        'uid=$uid error=$error',
      );
    }
  }

  static String? _stringOrNull(dynamic value) {
    return value is String && value.isNotEmpty ? value : null;
  }

  static String _fileName(String path) {
    final normalized = path.replaceAll('/', Platform.pathSeparator);
    return normalized.split(Platform.pathSeparator).last;
  }

  /// Best-effort recovery of the public ID for legacy documents that only
  /// store a URL. Handles simple Cloudinary URLs (no transformation segments)
  /// under the profile folder; anything else is skipped so the old asset is
  /// never deleted incorrectly.
  static String? _legacyPublicId(dynamic urlValue) {
    if (urlValue is! String || urlValue.isEmpty) return null;

    final uri = Uri.tryParse(urlValue);
    if (uri == null) return null;

    final segments = uri.pathSegments;
    final uploadIndex = segments.indexOf('upload');
    if (uploadIndex == -1 || uploadIndex + 1 >= segments.length) return null;
    if (!RegExp(r'^v\d+$').hasMatch(segments[uploadIndex + 1])) return null;

    final tail = segments.sublist(uploadIndex + 2);
    // Require the simple <folder>/<public id>.<ext> path so transformation
    // segments can never be mistaken for part of the public ID.
    if (tail.length != 3) return null;
    if (tail[0] != 'kisan' || tail[1] != 'profile_pictures') return null;

    final fileName = tail[2];
    final dot = fileName.lastIndexOf('.');
    if (dot <= 0) return null;

    final publicId = '$_folder/${fileName.substring(0, dot)}';
    if (!publicId.startsWith('$_folder/profile_')) return null;
    return publicId;
  }
}