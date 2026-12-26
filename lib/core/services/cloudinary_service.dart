import 'dart:io';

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

  CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
    required this.resourceType,
    required this.bytes,
    required this.format,
    this.originalFilename,
  });

  factory CloudinaryUploadResult.fromJson(Map<String, dynamic> json) {
    return CloudinaryUploadResult(
      secureUrl: json['secure_url'] as String? ?? '',
      publicId: json['public_id'] as String? ?? '',
      resourceType: json['resource_type'] as String? ?? 'image',
      bytes: (json['bytes'] as num?)?.toInt() ?? 0,
      format: json['format'] as String? ?? '',
      originalFilename: json['original_filename'] as String?,
    );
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

  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();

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
    // For images, compress if needed before validating and uploading
    File fileToUpload = file;
    if (!allowDocuments) {
      fileToUpload = await compressImageIfNeeded(file);
    }

    await validateFile(fileToUpload, allowDocuments: allowDocuments);

    final uri = Uri.parse(CloudinaryConfig.uploadUrl);
    final fileBytes = await fileToUpload.readAsBytes();

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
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

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = _decodeJson(response.body);
      return CloudinaryUploadResult.fromJson(json);
    }

    final errorBody = _decodeJson(response.body);
    final errorMessage = errorBody['error']?['message'] ??
        errorBody['message'] ??
        'Upload failed with status ${response.statusCode}';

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
      return _parseJson(body);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Map<String, dynamic> _parseJson(String body) {
    final result = <String, dynamic>{};
    final trimmed = body.trim();
    if (!trimmed.startsWith('{')) return result;

    int depth = 0;
    String? currentKey;
    StringBuffer currentValue = StringBuffer();
    bool inString = false;
    bool escapeNext = false;

    for (int i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];

      if (escapeNext) {
        currentValue.write(ch);
        escapeNext = false;
        continue;
      }

      if (ch == '\\' && inString) {
        escapeNext = true;
        currentValue.write(ch);
        continue;
      }

      if (ch == '"') {
        inString = !inString;
        if (!inString && currentKey == null) {
          currentKey = currentValue.toString().trim();
          currentValue.clear();
        } else if (!inString && currentKey != null) {
          result[currentKey] = _coerceValue(currentValue.toString().trim());
          currentKey = null;
          currentValue.clear();
        } else {
          currentValue.write(ch);
        }
        continue;
      }

      if (!inString) {
        if (ch == '{' || ch == '[') depth++;
        if (ch == '}' || ch == ']') depth--;
        if (ch == ',' && depth == 0 && currentKey != null) {
          result[currentKey] = _coerceValue(currentValue.toString().trim());
          currentKey = null;
          currentValue.clear();
        } else if (ch == ':' && depth == 0) {
          continue;
        } else if (depth == 0 && ch != ' ' && ch != '\t' && ch != '\n' && ch != '\r') {
          currentValue.write(ch);
        }
        continue;
      }

      currentValue.write(ch);
    }

    if (currentKey != null && currentValue.isNotEmpty) {
      result[currentKey] = _coerceValue(currentValue.toString().trim());
    }

    return result;
  }

  dynamic _coerceValue(String value) {
    if (value.isEmpty) return '';
    if (value.startsWith('"') && value.endsWith('"')) {
      return value.substring(1, value.length - 1);
    }
    if (value == 'true') return true;
    if (value == 'false') return false;
    if (value == 'null') return null;
    if (int.tryParse(value) != null) return int.parse(value);
    if (double.tryParse(value) != null) return double.parse(value);
    return value;
  }

  http.MediaType _mediaTypeFromMime(String mimeType) {
    final parts = mimeType.split('/');
    if (parts.length == 2) {
      return http.MediaType(parts[0], parts[1]);
    }
    return http.MediaType('application', 'octet-stream');
  }
}
