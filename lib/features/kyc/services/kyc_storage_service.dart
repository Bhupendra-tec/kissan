import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../models/kyc_document_model.dart';
import '../../home/screens/main_navigation_screen.dart';

class UploadedDocResult {
  final String publicId;
  final String assetId;
  final String resourceType;
  final String assetType;
  final String format;
  final int fileSize;

  UploadedDocResult({
    required this.publicId,
    required this.assetId,
    required this.resourceType,
    required this.assetType,
    required this.format,
    required this.fileSize,
  });
}

class KycStorageService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final http.Client _httpClient;

  KycStorageService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  /// Requests a signed authorization from Flask and uploads directly
  /// to Cloudinary. The Cloudinary API secret never enters the app.
  Future<UploadedDocResult> uploadDocument(
    String userId,
    String documentKey,
    File file,
  ) async {
    final currentUser = _auth.currentUser;

    if (currentUser == null || currentUser.uid != userId) {
      throw Exception('Authentication error. Please log in again.');
    }

    final fileSize = await file.length();

    if (fileSize <= 0 || fileSize > 5 * 1024 * 1024) {
      throw Exception('File must be between 1 byte and 5 MB.');
    }

    final fileName = file.path.split('/').last;
    final extension = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';

    if (!['jpg', 'jpeg', 'png', 'pdf'].contains(extension)) {
      throw Exception('Unsupported file format.');
    }

    final resourceType = extension == 'pdf' ? 'raw' : 'image';

    // Step 1: Obtain Firebase ID token.
    final idToken = await currentUser.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Could not verify your login session.');
    }

    // Step 2: Request upload signature from Flask.
    final signatureResponse = await _httpClient
        .post(
          ApiConfig.kycUploadSignatureUri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $idToken',
          },
          body: jsonEncode({
            'documentKey': documentKey,
            'format': extension,
            'fileSize': fileSize,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final signatureData = jsonDecode(signatureResponse.body);

    if (signatureResponse.statusCode != 200 ||
        signatureData['success'] != true) {
      throw Exception(
        signatureData['message'] ?? 'Could not authorize document upload.',
      );
    }

    final upload = signatureData['upload'];

    if (upload == null) {
      throw Exception('Invalid upload authorization response.');
    }

    final cloudName = upload['cloudName'] as String;
    final apiKey = upload['apiKey'] as String;
    final signature = upload['signature'] as String;
    final timestamp = upload['timestamp'].toString();
    final folder = upload['folder'] as String;
    final publicId = upload['publicId'] as String;
    final assetType = upload['assetType'] as String;
    final allowedFormats = upload['allowedFormats'] as String;

    if (upload['resourceType'] != resourceType) {
      throw Exception('Invalid upload resource type.');
    }

    // Step 3: Upload directly to Cloudinary.
    final cloudinaryUri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/upload',
    );

    final request = http.MultipartRequest('POST', cloudinaryUri);

    request.fields.addAll({
      'api_key': apiKey,
      'timestamp': timestamp,
      'folder': folder,
      'public_id': publicId,
      'type': assetType,
      'overwrite': 'false',
      'allowed_formats': allowedFormats,
      'signature': signature,
    });

    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedResponse = await _httpClient
        .send(request)
        .timeout(const Duration(minutes: 2));

    final uploadResponse = await http.Response.fromStream(streamedResponse);

    final cloudinaryData = jsonDecode(uploadResponse.body);

    if (uploadResponse.statusCode != 200) {
      throw Exception(
        cloudinaryData['error']?['message'] ?? 'Cloudinary upload failed.',
      );
    }

    // Step 4: Validate the essential Cloudinary response fields.
    final uploadedPublicId = cloudinaryData['public_id'] as String?;
    final uploadedAssetId = cloudinaryData['asset_id'] as String?;
    final uploadedResourceType = cloudinaryData['resource_type'] as String?;
    final uploadedType = cloudinaryData['type'] as String?;
    final uploadedFormat = cloudinaryData['format'] as String?;
    final uploadedBytes = cloudinaryData['bytes'];

    final expectedPublicId = '$folder/$publicId';

    if (uploadedPublicId != expectedPublicId ||
        uploadedAssetId == null ||
        uploadedResourceType != resourceType ||
        uploadedType != assetType ||
        uploadedFormat == null ||
        uploadedBytes is! int ||
        uploadedBytes <= 0 ||
        uploadedBytes > 5 * 1024 * 1024) {
      throw Exception('Uploaded file verification failed. Contact support.');
    }

    return UploadedDocResult(
      publicId: uploadedPublicId!,
      assetId: uploadedAssetId,
      resourceType: uploadedResourceType!,
      assetType: uploadedType!,
      format: uploadedFormat,
      fileSize: uploadedBytes,
    );
  }

  /// Sends verified Cloudinary metadata to Flask.
  /// Flask verifies the assets and writes the Firestore records.
  Future<void> submitKycData({
    required String userId,
    required String fullName,
    required String email,
    required UserRole role,
    required Map<String, dynamic> textFieldsData,
    required List<KycDocumentData> uploadedDocuments,
  }) async {
    final currentUser = _auth.currentUser;

    if (currentUser == null || currentUser.uid != userId) {
      throw Exception('Authentication error. Please log in again.');
    }

    final idToken = await currentUser.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Could not verify your login session.');
    }

    final response = await _httpClient
        .post(
          ApiConfig.kycSubmitUri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $idToken',
          },
          body: jsonEncode({
            'personalDetails': textFieldsData,
            'documents': uploadedDocuments
                .map((document) => document.toMap())
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 60));

    Map<String, dynamic> responseData;

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid response format.');
      }
      responseData = decoded;
    } catch (_) {
      throw Exception(
        'The server returned an invalid response '
        '(HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode != 200 || responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Could not submit KYC documents.',
      );
    }
  }

  void dispose() {
    _httpClient.close();
  }
}
