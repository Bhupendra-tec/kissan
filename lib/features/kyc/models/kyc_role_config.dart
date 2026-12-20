import 'kyc_document_model.dart';
import '../../home/screens/main_navigation_screen.dart';

class KycRoleConfig {
  static List<KycDocumentConfig> getDocumentsForRole(UserRole? role) {
    switch (role) {
      case UserRole.farmer:
        return [
          const KycDocumentConfig(
            key: 'citizenship_front',
            title: 'Citizenship / National ID (Front)',
            description: 'Clear photo of the front side',
          ),
          const KycDocumentConfig(
            key: 'citizenship_back',
            title: 'Citizenship / National ID (Back)',
            description: 'Clear photo of the back side',
          ),
          const KycDocumentConfig(
            key: 'farm_registration',
            title: 'Farm Registration',
            description: 'Optional farm registration certificate',
            isRequired: false,
          ),
        ];
      case UserRole.buyer:
        return [
          const KycDocumentConfig(
            key: 'citizenship_front',
            title: 'Citizenship / National ID (Front)',
            description: 'Clear photo of the front side',
          ),
          const KycDocumentConfig(
            key: 'business_registration',
            title: 'Business Registration (If applicable)',
            description: 'Company or VAT/PAN certificate',
            isRequired: false,
          ),
        ];
      case UserRole.wholesaler:
        return [
          const KycDocumentConfig(
            key: 'owner_identity',
            title: 'Owner Identity Document',
            description: 'Citizenship or National ID',
          ),
          const KycDocumentConfig(
            key: 'business_registration',
            title: 'Business Registration Certificate',
            description: 'Official company registration',
          ),
          const KycDocumentConfig(
            key: 'tax_certificate',
            title: 'PAN/VAT Certificate',
            description: 'Tax clearance or registration',
          ),
        ];
      case UserRole.vet:
        return [
          const KycDocumentConfig(
            key: 'citizenship_front',
            title: 'Citizenship / National ID',
            description: 'Clear photo of identity document',
          ),
          const KycDocumentConfig(
            key: 'academic_certificate',
            title: 'Academic Qualification Certificate',
            description: 'Degree or diploma',
          ),
          const KycDocumentConfig(
            key: 'professional_license',
            title: 'Professional License / Registration',
            description: 'Veterinary Council registration',
          ),
        ];
      case UserRole.logisticProvider:
        return [
          const KycDocumentConfig(
            key: 'citizenship_front',
            title: 'Identity Document',
            description: 'Citizenship or National ID',
          ),
          const KycDocumentConfig(
            key: 'driving_license',
            title: 'Driving License',
            description: 'Valid driver license',
          ),
          const KycDocumentConfig(
            key: 'vehicle_registration',
            title: 'Vehicle Registration (Blue Book)',
            description: 'Official vehicle documents',
          ),
          const KycDocumentConfig(
            key: 'vehicle_insurance',
            title: 'Vehicle Insurance',
            description: 'Optional insurance document',
            isRequired: false,
          ),
        ];
      default:
        return [];
    }
  }
}
