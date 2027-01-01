class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'KISSAN_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5001',
  );

  static const String kycUploadSignatureEndpoint = '/api/kyc/upload-signature';

  static const String kycSubmitEndpoint = '/api/kyc/submit';

  static const String profileDeleteImageEndpoint = '/api/profile/delete-image';

  static Uri get kycUploadSignatureUri =>
      Uri.parse('$baseUrl$kycUploadSignatureEndpoint');

  static Uri get kycSubmitUri => Uri.parse('$baseUrl$kycSubmitEndpoint');

  static Uri get profileDeleteImageUri =>
      Uri.parse('$baseUrl$profileDeleteImageEndpoint');
}
