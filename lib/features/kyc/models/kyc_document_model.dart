class KycDocumentConfig {
  final String key;
  final String title;
  final String description;
  final bool isRequired;

  const KycDocumentConfig({
    required this.key,
    required this.title,
    required this.description,
    this.isRequired = true,
  });
}

class KycDocumentData {
  final String documentKey;
  final String publicId;
  final String assetId;
  final String resourceType;
  final String assetType;
  final String format;
  final String fileName;
  final int fileSize;
  final String mimeType;

  KycDocumentData({
    required this.documentKey,
    required this.publicId,
    required this.assetId,
    required this.resourceType,
    required this.assetType,
    required this.format,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
  });

  Map<String, dynamic> toMap() {
    return {
      'documentKey': documentKey,
      'publicId': publicId,
      'assetId': assetId,
      'resourceType': resourceType,
      'assetType': assetType,
      'format': format,
      'fileName': fileName,
      'fileSize': fileSize,
      'mimeType': mimeType,
      'storageProvider': 'cloudinary',
      'uploadedAt': DateTime.now().toIso8601String(),
    };
  }
}
