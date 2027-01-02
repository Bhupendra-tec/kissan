import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ChatImageUploadService {
  static const String _cloudName = 'nkahfbdr';
  static const String _uploadPreset = 'kissan_chat_unsigned';
  static const int _maxFileSize = 5 * 1024 * 1024;

  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png'};

  Future<String> uploadImage(XFile image) async {
    final file = File(image.path);
    final extension = image.path.split('.').last.toLowerCase();

    if (!_allowedExtensions.contains(extension)) {
      throw Exception('Only JPG, JPEG and PNG images are allowed.');
    }

    final fileSize = await file.length();

    if (fileSize == 0) {
      throw Exception('The selected image is empty.');
    }

    if (fileSize > _maxFileSize) {
      throw Exception('Image size must not exceed 5 MB.');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final Map<String, dynamic> responseData;

    try {
      responseData = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Cloudinary returned an invalid response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = responseData['error'];
      final message = error is Map ? error['message']?.toString() : null;

      throw Exception(message ?? 'Image upload failed.');
    }

    final secureUrl = responseData['secure_url']?.toString();

    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary did not return an image URL.');
    }

    return secureUrl;
  }
}
