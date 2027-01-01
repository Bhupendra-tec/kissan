import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:mime/mime.dart';
import '../config/cloudinary_config.dart';

class CloudinaryUploadException implements Exception {
  final String message;
  final int? statusCode;

  CloudinaryUploadException(this.message, [this.statusCode]);

  @override
  String toString() =>
      'CloudinaryUploadException: $message${statusCode != null ? ' (status: $statusCode)' : ''}';
}

class CloudinaryUploadResult {
  final String secureUrl;
  final String publicId;
  final String resourceType;
  final int bytes;
  final String format;
  final String? originalFilename;
  final String? assetId;
  final bool? existing;
  final int? version;
  final String? etag;
  final String? displayName;
  final DateTime? createdAt;
  final int uploadedBytes;

  CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
    required this.resourceType,
    required this.bytes,
    required this.format,
    this.originalFilename,
    this.assetId,
    this.existing,
    this.version,
    this.etag,
    this.displayName,
    this.createdAt,
    this.uploadedBytes = 0,
  });

  factory CloudinaryUploadResult.fromJson(
    Map<String, dynamic> json, {
    int uploadedBytes = 0,
  }) {
    return CloudinaryUploadResult(
      secureUrl: json['secure_url'] as String? ?? '',
      publicId: json['public_id'] as String? ?? '',
      resourceType: json['resource_type'] as String? ?? 'image',
      bytes: (json['bytes'] as num?)?.toInt() ?? 0,
      format: json['format'] as String? ?? '',
      originalFilename: json['original_filename'] as String?,
      assetId: json['asset_id'] as String?,
      existing: _parseBool(json['existing']),
      version: (json['version'] as num?)?.toInt(),
      etag: json['etag'] as String?,
      displayName: json['display_name'] as String?,
      createdAt: _parseDateTime(json['created_at']),
      uploadedBytes: uploadedBytes,
    );
  }

  static bool? _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase();
      if (normalized == 'true') return true;
      if (normalized == 'false') return false;
    }
    return null;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt() * 1000);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
      final asSeconds = int.tryParse(value);
      if (asSeconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(asSeconds * 1000);
      }
    }
    return null;
  }
}

class CloudinaryService {
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB

  static const Set<String> allowedImageMimeTypes = {
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif',
  };

  static const Set<String> allowedDocumentMimeTypes = {
    'application/pdf',
  };

  static const String sizeExceededMessage =
      'Image size must not exceed 5 MB. Please select another image.';

  final http.Client _client;
  final String? _uploadUrl;
  final String? _uploadPreset;

  CloudinaryService({
    http.Client? client,
    String? uploadUrl,
    String? uploadPreset,
  })  : _client = client ?? http.Client(),
        _uploadUrl = uploadUrl,
        _uploadPreset = uploadPreset;

  Future<void> validateFile(File file, {bool allowDocuments = false}) async {
    if (!await file.exists()) {
      throw CloudinaryUploadException('File does not exist: ${file.path}');
    }

    final fileSize = await file.length();
    if (fileSize == 0) {
      throw CloudinaryUploadException('File is empty');
    }

    final mimeType = lookupMimeType(file.path);
    if (mimeType == null) {
      throw CloudinaryUploadException('Unable to detect file type');
    }

    final allowed = allowDocuments
        ? {...allowedImageMimeTypes, ...allowedDocumentMimeTypes}
        : allowedImageMimeTypes;

    if (!allowed.contains(mimeType)) {
      throw CloudinaryUploadException('Unsupported file type: $mimeType');
    }

    if (fileSize > maxFileSizeBytes && !allowDocuments) {
      throw CloudinaryUploadException(sizeExceededMessage);
    }
  }

  /// Compresses an image file if it exceeds the maximum size.
  /// Returns the original file if it's already within limits,
  /// or a compressed File if resizing was needed.
  Future<File> compressImageIfNeeded(File file) async {
    final fileSize = await file.length();
    if (fileSize <= maxFileSizeBytes) {
      return file;
    }

    final mimeType = lookupMimeType(file.path);
    if (mimeType == null ||
        !allowedImageMimeTypes.contains(mimeType)) {
      throw CloudinaryUploadException(sizeExceededMessage);
    }

    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw CloudinaryUploadException('Unable to decode image for compression');
    }

    const maxDimension = 1600;
    final List<int> qualityLevels = [85, 75, 65, 55, 45];

    for (final quality in qualityLevels) {
      final resized = _resizeToFit(image, maxDimension);
      final compressedBytes = img.encodeJpg(resized, quality: quality);

      if (compressedBytes.length <= maxFileSizeBytes) {
        final compressedFile = File(
          '${Directory.systemTemp.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        await compressedFile.writeAsBytes(compressedBytes);
        return compressedFile;
      }
    }

    throw CloudinaryUploadException(sizeExceededMessage);
  }

  img.Image _resizeToFit(img.Image image, int maxDimension) {
    if (image.width <= maxDimension && image.height <= maxDimension) {
      return image;
    }

    if (image.width > image.height) {
      return img.copyResize(image, width: maxDimension);
    } else {
      return img.copyResize(image, height: maxDimension);
    }
  }

  Future<CloudinaryUploadResult> uploadFile(
    File file, {
    String? folder,
    String? publicId,
    bool allowDocuments = false,
    void Function(double progress)? onProgress,
  }) async {
    final sourceFileName = file.path.split(Platform.pathSeparator).last;
    final fileSize = await file.length();
    debugPrint('[CloudinaryService] upload START fileName=$sourceFileName fileSize=$fileSize folder=$folder publicId=$publicId allowDocuments=$allowDocuments');

    // For images, compress if needed before validating and uploading
    File fileToUpload = file;
    if (!allowDocuments) {
      fileToUpload = await compressImageIfNeeded(file);
    }

    await validateFile(fileToUpload, allowDocuments: allowDocuments);

    final uploadedFileName = fileToUpload.path.split(Platform.pathSeparator).last;
    final uploadedFileSize = await fileToUpload.length();
    debugPrint(
      '[CloudinaryService] upload VALIDATED fileName=$uploadedFileName fileSize=$uploadedFileSize folder=$folder publicId=$publicId allowDocuments=$allowDocuments',
    );

    // NOTE: Unsigned upload presets force overwrite=false in Cloudinary, even
    // if overwrite=true is sent in the request or preset. Profile picture
    // replacement therefore uses a unique public ID (see ProfileImageService)
    // and deletes the superseded asset through a trusted backend.
    final uploadUrl = _uploadUrl ?? CloudinaryConfig.uploadUrl;
    final uploadPreset = _uploadPreset ?? CloudinaryConfig.uploadPreset;
    final uri = Uri.parse(uploadUrl);
    final fileBytes = await fileToUpload.readAsBytes();

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['resource_type'] = allowDocuments ? 'raw' : 'image';

    if (folder != null && folder.isNotEmpty) {
      request.fields['folder'] = folder;
    }
    if (publicId != null && publicId.isNotEmpty) {
      request.fields['public_id'] = publicId;
    }

    final mimeType = lookupMimeType(fileToUpload.path) ?? 'application/octet-stream';
    final fileName = fileToUpload.path.split(Platform.pathSeparator).last;

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
        contentType: _mediaTypeFromMime(mimeType),
      ),
    );

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    debugPrint(
      '[CloudinaryService] upload RESPONSE statusCode=${response.statusCode} contentType=${response.headers[HttpHeaders.contentTypeHeader]} body=${response.body}',
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = _decodeJson(response.body);
      final result = CloudinaryUploadResult.fromJson(
        json,
        uploadedBytes: uploadedFileSize,
      );

      if (result.secureUrl.isEmpty) {
        debugPrint(
          '[CloudinaryService] upload FAILED statusCode=${response.statusCode} error=Cloudinary returned an empty secure_url. body=${response.body}',
        );
        throw CloudinaryUploadException(
          'Cloudinary returned an empty image URL (secure_url missing)',
          response.statusCode,
        );
      }

      if (result.publicId.isEmpty) {
        debugPrint(
          '[CloudinaryService] upload FAILED statusCode=${response.statusCode} error=Cloudinary returned an empty public_id. body=${response.body}',
        );
        throw CloudinaryUploadException(
          'Cloudinary returned an empty public_id',
          response.statusCode,
        );
      }

      if (result.bytes <= 0) {
        debugPrint(
          '[CloudinaryService] upload FAILED statusCode=${response.statusCode} error=Cloudinary returned invalid bytes=${result.bytes}. body=${response.body}',
        );
        throw CloudinaryUploadException(
          'Cloudinary returned invalid asset bytes',
          response.statusCode,
        );
      }

      if (result.bytes != result.uploadedBytes) {
        debugPrint(
          '[CloudinaryService] upload WARNING cloudinaryBytes=${result.bytes} uploadedBytes=${result.uploadedBytes} publicId=${result.publicId} (compression/transformation may explain this)',
        );
      }

      debugPrint(
        '[CloudinaryService] upload SUCCESS statusCode=${response.statusCode} public_id=${result.publicId} existing=${result.existing?.toString() ?? 'null'} version=${result.version?.toString() ?? 'null'} bytes=${result.bytes} etag=${result.etag ?? 'null'} asset_id=${result.assetId ?? 'null'} display_name=${result.displayName ?? 'null'} format=${result.format} uploadedBytes=${result.uploadedBytes} originalFilename=${result.originalFilename ?? 'null'} secure_url=${result.secureUrl}',
      );
      return result;
    }

    final errorBody = _decodeJson(response.body);
    final errorMessage = errorBody['error']?['message'] ??
        errorBody['message'] ??
        'Upload failed with status ${response.statusCode}';

    debugPrint(
      '[CloudinaryService] upload FAILED statusCode=${response.statusCode} errorMessage=$errorMessage',
    );

    throw CloudinaryUploadException(errorMessage.toString(), response.statusCode);
  }

  Future<bool> deleteFile(String publicId, {String resourceType = 'image'}) async {
    // Unsigned upload presets typically do not support delete.
    // Delete is a signed operation requiring API secret.
    // This is a placeholder for future signed-delete support via backend.
    return false;
  }

  Map<String, dynamic> _decodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  http.MediaType _mediaTypeFromMime(String mimeType) {
    final parts = mimeType.split('/');
    if (parts.length == 2) {
      return http.MediaType(parts[0], parts[1]);
    }
    return http.MediaType('application', 'octet-stream');
  }
}
