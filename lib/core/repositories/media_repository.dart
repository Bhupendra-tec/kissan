import 'dart:io';

/// Abstract contract for media uploads to Cloudinary.
abstract class MediaRepository {
  /// Uploads an image file to Cloudinary and returns the secure URL.
  Future<String> uploadImage({
    required File file,
    String? folder,
    String? publicId,
    void Function(double progress)? onProgress,
  });

  /// Uploads a document (e.g. PDF) to Cloudinary and returns the secure URL.
  Future<String> uploadDocument({
    required File file,
    String? folder,
    String? publicId,
    void Function(double progress)? onProgress,
  });

  /// Deletes a media file from Cloudinary by public ID.
  /// Note: Unsigned upload presets do not support delete; returns false.
  Future<bool> deleteMedia({
    required String publicId,
    String resourceType = 'image',
  });
}
