import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryConfig {
  CloudinaryConfig._();

  static String? _cloudName;
  static String? _uploadPreset;
  static String? _apiKey;

  static bool get isInitialized => _cloudName != null && _uploadPreset != null;

  static String get cloudName {
    if (_cloudName == null) {
      throw StateError(
        'CloudinaryConfig.cloudName not initialized. Call CloudinaryConfig.init() first.',
      );
    }
    return _cloudName!;
  }

  static String get uploadPreset {
    if (_uploadPreset == null) {
      throw StateError(
        'CloudinaryConfig.uploadPreset not initialized. Call CloudinaryConfig.init() first.',
      );
    }
    return _uploadPreset!;
  }

  static String? get apiKey => _apiKey;

  static String get uploadUrl => 'https://api.cloudinary.com/v1_1/$cloudName/upload';

  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
    _cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'];
    _uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'];
    _apiKey = dotenv.env['CLOUDINARY_API_KEY'];

    if (_cloudName == null || _cloudName!.isEmpty) {
      throw StateError('CLOUDINARY_CLOUD_NAME is not set in .env');
    }
    if (_uploadPreset == null || _uploadPreset!.isEmpty) {
      throw StateError('CLOUDINARY_UPLOAD_PRESET is not set in .env');
    }
  }
}
