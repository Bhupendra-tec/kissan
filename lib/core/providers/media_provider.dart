import 'dart:io';

import 'package:flutter/foundation.dart';
import '../repositories/media_repository.dart';
import '../repositories/media_repository_impl.dart';

enum MediaUploadStatus { idle, uploading, success, failure }

class MediaProvider extends ChangeNotifier {
  final MediaRepository _repository;

  MediaUploadStatus _status = MediaUploadStatus.idle;
  double _progress = 0.0;
  String? _secureUrl;
  String? _errorMessage;
  bool _isUploading = false;

  MediaProvider({MediaRepository? repository})
      : _repository = repository ?? MediaRepositoryImpl();

  MediaUploadStatus get status => _status;
  double get progress => _progress;
  String? get secureUrl => _secureUrl;
  String? get errorMessage => _errorMessage;
  bool get isUploading => _isUploading;

  void _setIdle() {
    _status = MediaUploadStatus.idle;
    _progress = 0.0;
    _errorMessage = null;
    _isUploading = false;
    notifyListeners();
  }

  void _setUploading() {
    _status = MediaUploadStatus.uploading;
    _progress = 0.0;
    _errorMessage = null;
    _isUploading = true;
    notifyListeners();
  }

  void _setProgress(double value) {
    _progress = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void _setSuccess(String url) {
    _status = MediaUploadStatus.success;
    _secureUrl = url;
    _progress = 1.0;
    _isUploading = false;
    notifyListeners();
  }

  void _setFailure(String message) {
    _status = MediaUploadStatus.failure;
    _errorMessage = message;
    _isUploading = false;
    notifyListeners();
  }

  void reset() {
    _secureUrl = null;
    _setIdle();
  }

  Future<String?> uploadImage({
    required File file,
    String? folder,
    String? publicId,
  }) async {
    _setUploading();
    try {
      final url = await _repository.uploadImage(
        file: file,
        folder: folder,
        publicId: publicId,
        onProgress: _setProgress,
      );
      _setSuccess(url);
      return url;
    } catch (e) {
      _setFailure(e.toString());
      return null;
    }
  }

  Future<String?> uploadDocument({
    required File file,
    String? folder,
    String? publicId,
  }) async {
    _setUploading();
    try {
      final url = await _repository.uploadDocument(
        file: file,
        folder: folder,
        publicId: publicId,
        onProgress: _setProgress,
      );
      _setSuccess(url);
      return url;
    } catch (e) {
      _setFailure(e.toString());
      return null;
    }
  }

  Future<bool> deleteMedia({
    required String publicId,
    String resourceType = 'image',
  }) async {
    try {
      return await _repository.deleteMedia(
        publicId: publicId,
        resourceType: resourceType,
      );
    } catch (e) {
      _setFailure(e.toString());
      return false;
    }
  }
}
