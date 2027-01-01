import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kissan/core/services/cloudinary_service.dart';
import 'package:kissan/core/services/profile_image_cleanup_service.dart';
import 'package:kissan/core/services/profile_image_service.dart';
import 'package:kissan/core/services/profile_image_store.dart';
import 'package:kissan/core/repositories/media_repository.dart';

class _CapturingClient extends http.BaseClient {
  _CapturingClient(this.responseBody);

  final String responseBody;
  http.MultipartRequest? captured;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    captured = request as http.MultipartRequest;
    final body = utf8.encode(responseBody);
    return Future.value(
      http.StreamedResponse(
        Stream.value(body),
        200,
        headers: {'content-type': 'application/json'},
        contentLength: body.length,
      ),
    );
  }

  @override
  void close() {}
}

class _FakeStore implements ProfileImageStore {
  Map<String, dynamic>? data;
  final List<Map<String, dynamic>> saved = [];
  final List<String> cleared = [];

  @override
  Future<Map<String, dynamic>?> readProfile(String uid) async => data;

  @override
  Future<void> saveProfileImage(String uid, Map<String, dynamic> data) async {
    saved.add(data);
    this.data = {...?this.data, ...data};
  }

  @override
  Future<void> clearPreviousPublicId(String uid) async {
    cleared.add(uid);
    if (data != null) {
      data = Map<String, dynamic>.of(data!)
        ..remove('previousProfileImagePublicId');
    }
  }
}

class _FakeMediaRepository implements MediaRepository {
  _FakeMediaRepository(this.responses);

  final List<CloudinaryUploadResult> responses;
  final List<String> requestedPublicIds = [];
  final List<String> returnedPublicIds = [];
  final List<File> files = [];

  @override
  Future<CloudinaryUploadResult> uploadImageResult({
    required File file,
    String? folder,
    String? publicId,
    void Function(double progress)? onProgress,
  }) async {
    requestedPublicIds.add(publicId!);
    files.add(file);
    final result = responses.removeAt(0);
    returnedPublicIds.add(result.publicId);
    return result;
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
    throw UnimplementedError();
  }

  @override
  Future<bool> deleteMedia({
    required String publicId,
    String resourceType = 'image',
  }) async =>
      false;
}

class _FakeDeleter implements ProfileImageDeleter {
  _FakeDeleter({this.fail = false});

  bool fail;
  final List<String> deleted = [];

  @override
  Future<bool> deleteAsset(String publicId) async {
    deleted.add(publicId);
    return !fail;
  }
}

CloudinaryUploadResult _result({
  required String publicId,
  required String secureUrl,
  bool existing = false,
  int version = 2,
  int bytes = 100,
  String etag = 'etag-1',
  String assetId = 'asset-1',
}) {
  return CloudinaryUploadResult(
    secureUrl: secureUrl,
    publicId: publicId,
    resourceType: 'image',
    bytes: bytes,
    format: 'jpg',
    existing: existing,
    version: version,
    etag: etag,
    assetId: assetId,
    uploadedBytes: bytes,
  );
}

void main() {
  late Directory tempDir;
  late File imageFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('profile_image_test_');
    imageFile = File('${tempDir.path}/selected.jpg');
    await imageFile.writeAsBytes(List<int>.generate(64, (index) => index));
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  group('CloudinaryUploadResult', () {
    test('parses replacement metadata from the Cloudinary response', () {
      final result = CloudinaryUploadResult.fromJson(
        {
          'secure_url':
              'https://res.cloudinary.com/demo/image/upload/v7/'
              'kisan/profile_pictures/profile_user_7.jpg',
          'public_id': 'kisan/profile_pictures/profile_user_7',
          'resource_type': 'image',
          'bytes': 2048,
          'format': 'jpg',
          'version': 7,
          'etag': 'etag-7',
          'asset_id': 'asset-7',
          'display_name': 'old-name',
          'original_filename': 'selected.jpg',
          'existing': false,
          'created_at': 1700000000,
        },
        uploadedBytes: 2048,
      );

      expect(result.secureUrl, isNotEmpty);
      expect(result.publicId, 'kisan/profile_pictures/profile_user_7');
      expect(result.existing, isFalse);
      expect(result.version, 7);
      expect(result.bytes, 2048);
      expect(result.etag, 'etag-7');
      expect(result.assetId, 'asset-7');
      expect(result.displayName, 'old-name');
      expect(result.originalFilename, 'selected.jpg');
      expect(result.uploadedBytes, 2048);
    });
  });

  group('CloudinaryService upload request', () {
    test('sends the requested public id and never sends overwrite', () async {
      final client = _CapturingClient(
        jsonEncode({
          'secure_url':
              'https://res.cloudinary.com/demo/image/upload/v7/'
              'kisan/profile_pictures/profile_user_7.jpg',
          'public_id': 'kisan/profile_pictures/profile_user_7',
          'resource_type': 'image',
          'bytes': 64,
          'format': 'jpg',
          'version': 7,
          'etag': 'etag-7',
          'asset_id': 'asset-7',
          'existing': false,
          'original_filename': 'selected.jpg',
        }),
      );

      final service = CloudinaryService(
        client: client,
        uploadUrl: 'https://api.example.com/upload',
        uploadPreset: 'test_preset',
      );

      final result = await service.uploadFile(
        imageFile,
        folder: 'kisan/profile_pictures',
        publicId: 'profile_user_7',
      );

      expect(client.captured, isNotNull);
      expect(client.captured!.method, 'POST');
      expect(client.captured!.fields['upload_preset'], 'test_preset');
      expect(client.captured!.fields['folder'], 'kisan/profile_pictures');
      expect(client.captured!.fields['public_id'], 'profile_user_7');
      expect(client.captured!.fields.containsKey('overwrite'), isFalse);

      expect(result.publicId, 'kisan/profile_pictures/profile_user_7');
      expect(result.version, 7);
      expect(result.bytes, 64);
      expect(result.etag, 'etag-7');
      expect(result.existing, isFalse);
    });
  });

  group('ProfileImageService replacement', () {
    test('uses a unique public id, saves metadata, and deletes the legacy asset',
        () async {
      final oldPublicId = 'kisan/profile_pictures/profile_uid';
      final store = _FakeStore()
        ..data = {
          'profileImage':
              'https://res.cloudinary.com/demo/image/upload/v1/'
              'kisan/profile_pictures/profile_uid.jpg',
          'profileImageUrl':
              'https://res.cloudinary.com/demo/image/upload/v1/'
              'kisan/profile_pictures/profile_uid.jpg',
        };
      final media = _FakeMediaRepository([
        _result(
          publicId: 'kisan/profile_pictures/profile_uid_111_aa',
          secureUrl: 'https://res.cloudinary.com/demo/image/upload/v2/'
              'kisan/profile_pictures/profile_uid_111_aa.jpg',
          version: 2,
          bytes: 200,
          etag: 'etag-A',
        ),
      ]);
      final deleter = _FakeDeleter();
      final service = ProfileImageService(
        mediaRepository: media,
        store: store,
        cleanup: deleter,
      );

      final url = await service.uploadAndSaveProfileImage(imageFile, 'uid');

      expect(url, isNotEmpty);
      expect(media.requestedPublicIds.single, startsWith('profile_uid_'));
      expect(media.requestedPublicIds.single, isNot(oldPublicId));
      expect(store.data?['profileImageUrl'], url);
      expect(store.data?['profileImagePublicId'],
          media.returnedPublicIds.single);
      expect(media.returnedPublicIds.single,
          startsWith('kisan/profile_pictures/profile_uid_'));
      expect(store.data?['profileImageAssetId'], 'asset-1');
      expect(store.data?['profileImageVersion'], '2');
      expect(store.data?['profileImageEtag'], 'etag-A');
      expect(store.data?['profileImageBytes'], 200);
      expect(store.data?['previousProfileImagePublicId'], isNull);
      expect(deleter.deleted, contains(oldPublicId));
    });

    test('refuses to save when Cloudinary returns an existing asset',
        () async {
      final oldPublicId = 'kisan/profile_pictures/profile_uid';
      final store = _FakeStore()
        ..data = {
          'profileImageUrl': 'https://old.example/image.jpg',
          'profileImagePublicId': oldPublicId,
        };
      final media = _FakeMediaRepository([
        _result(
          publicId: oldPublicId,
          secureUrl: 'https://old.example/image.jpg',
          existing: true,
          version: 1,
          bytes: 10,
        ),
      ]);
      final deleter = _FakeDeleter();
      final service = ProfileImageService(
        mediaRepository: media,
        store: store,
        cleanup: deleter,
      );

      await expectLater(
        service.uploadAndSaveProfileImage(imageFile, 'uid'),
        throwsA(isA<CloudinaryUploadException>()),
      );

      expect(media.requestedPublicIds.single, startsWith('profile_uid_'));
      expect(media.requestedPublicIds.single, isNot(oldPublicId));
      expect(store.data?['profileImageUrl'], 'https://old.example/image.jpg');
      expect(store.data?['profileImagePublicId'], oldPublicId);
      expect(deleter.deleted, isEmpty);
    });

    test('keeps the old public id for retry when cleanup fails', () async {
      final oldPublicId = 'kisan/profile_pictures/profile_uid';
      final store = _FakeStore()
        ..data = {
          'profileImagePublicId': oldPublicId,
          'profileImageUrl': 'https://old.example/image.jpg',
        };
      final media = _FakeMediaRepository([
        _result(
          publicId: 'kisan/profile_pictures/profile_uid_111_aa',
          secureUrl: 'https://example.com/b.jpg',
          version: 2,
        ),
      ]);
      final deleter = _FakeDeleter(fail: true);
      final service = ProfileImageService(
        mediaRepository: media,
        store: store,
        cleanup: deleter,
      );

      final url = await service.uploadAndSaveProfileImage(imageFile, 'uid');

      expect(url, 'https://example.com/b.jpg');
      expect(store.data?['profileImageUrl'], 'https://example.com/b.jpg');
      expect(store.data?['previousProfileImagePublicId'], oldPublicId);
      expect(deleter.deleted, contains(oldPublicId));
    });

    test('uses a different unique public id for each replacement',
        () async {
      final store = _FakeStore()
        ..data = {
          'profileImagePublicId': 'kisan/profile_pictures/profile_uid',
          'profileImageUrl': 'https://old.example/image.jpg',
        };
      final media = _FakeMediaRepository([
        _result(
          publicId: 'kisan/profile_pictures/profile_uid_111_aa',
          secureUrl: 'https://example.com/a.jpg',
        ),
        _result(
          publicId: 'kisan/profile_pictures/profile_uid_222_bb',
          secureUrl: 'https://example.com/b.jpg',
          version: 3,
        ),
      ]);
      final deleter = _FakeDeleter();
      final service = ProfileImageService(
        mediaRepository: media,
        store: store,
        cleanup: deleter,
      );

      await service.uploadAndSaveProfileImage(imageFile, 'uid');
      await service.uploadAndSaveProfileImage(imageFile, 'uid');

      expect(media.requestedPublicIds, hasLength(2));
      expect(media.requestedPublicIds[0], isNot(media.requestedPublicIds[1]));
      expect(media.requestedPublicIds[0], startsWith('profile_uid_'));
      expect(media.requestedPublicIds[1], startsWith('profile_uid_'));
      expect(store.data?['profileImageUrl'], 'https://example.com/b.jpg');
      expect(store.data?['previousProfileImagePublicId'], isNull);
      expect(deleter.deleted, contains('kisan/profile_pictures/profile_uid'));
      expect(deleter.deleted, contains(media.returnedPublicIds[0]));
    });
  });
}