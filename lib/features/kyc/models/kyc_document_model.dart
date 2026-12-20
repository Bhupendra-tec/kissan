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
  final String filePath;
  final String fileName;
  final int fileSize;
  final String mimeType;
  final String? storageUrl;

  KycDocumentData({
    required this.documentKey,
    required this.filePath,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
    this.storageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'documentKey': documentKey,
      'fileName': fileName,
      'fileSize': fileSize,
      'mimeType': mimeType,
      'storageUrl': storageUrl,
      'uploadedAt': DateTime.now().toIso8601String(),
    };
  }
}
