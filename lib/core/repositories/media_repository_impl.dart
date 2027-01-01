import 'dart:io';

import '../services/cloudinary_service.dart';
import 'media_repository.dart';

class MediaRepositoryImpl implements MediaRepository {
  final CloudinaryService _cloudinaryService;

  MediaRepositoryImpl({CloudinaryService? cloudinaryService})
      : _cloudinaryService = cloudinaryService ?? CloudinaryService();

  @override
  Future<CloudinaryUploadResult> uploadImageResult({
    required File file,
    String? folder,
    String? publicId,
    void Function(double progress)? onProgress,
  }) {
    return _cloudinaryService.uploadFile(
      file,
      folder: folder,
      publicId: publicId,
      allowDocuments: false,
      onProgress: onProgress,
    );
  }

  @override
  Future<String> uploadImage({
    required File file,
    String? folder,
    String? publicId,
    void Function(double progress)? onProgress,
  }) async {
    final result = await uploadImageResult(
      file: file,
      folder: folder,
      publicId: publicId,
      onProgress: onProgress,
    );
    return result.secureUrl;
  }

  @override
  Future<String> uploadDocument({
    required File file,
    String? folder,
    String? publicId,
    void Function(double progress)? onProgress,
  }) async {
    final result = await _cloudinaryService.uploadFile(
      file,
      folder: folder,
      publicId: publicId,
      allowDocuments: true,
      onProgress: onProgress,
    );
    return result.secureUrl;
  }

  @override
  Future<bool> deleteMedia({
    required String publicId,
    String resourceType = 'image',
  }) async {
    return _cloudinaryService.deleteFile(publicId, resourceType: resourceType);
  }
}
