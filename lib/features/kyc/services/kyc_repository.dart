import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/kyc_document_model.dart';
import '../shared/theme/kyc_theme.dart';
import '../../home/screens/main_navigation_screen.dart';

export '../shared/theme/kyc_theme.dart' show KYCVerificationStatus;

class KycRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static final KycRepository _instance = KycRepository._internal();
  factory KycRepository() => _instance;
  KycRepository._internal();

  Future<KYCVerificationStatus> fetchKycStatus(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return KYCVerificationStatus.unverified;
      
      final data = doc.data()!;
      final kycStatus = data['kycStatus'] as String?;
      
      switch (kycStatus) {
        case 'verified':
          return KYCVerificationStatus.verified;
        case 'submitted':
          return KYCVerificationStatus.submitted;
        default:
          return KYCVerificationStatus.unverified;
      }
    } catch (e) {
      return KYCVerificationStatus.unverified;
    }
  }

  Future<void> updateKycStatus(String userId, KYCVerificationStatus status) async {
    try {
      final statusString = status.name;
      await _firestore.collection('users').doc(userId).update({
        'kycStatus': statusString,
        'kycUpdatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Handle error silently or log
    }
  }

  Future<void> submitKycData({
    required String userId,
    required UserRole role,
    required Map<String, dynamic> textFieldsData,
    required List<KycDocumentData> uploadedDocuments,
  }) async {
    final submissionId = _firestore.collection('kyc_submissions').doc().id;

    final docMap = uploadedDocuments.map((doc) => doc.toMap()).toList();

    final data = {
      'userId': userId,
      'role': role.name,
      'submissionId': submissionId,
      'status': 'submitted',
      'personalDetails': textFieldsData,
      'documents': docMap,
      'createdAt': FieldValue.serverTimestamp(),
      'submittedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final batch = _firestore.batch();

    final submissionRef = _firestore.collection('kyc_submissions').doc(userId);
    batch.set(submissionRef, data);

    final userRef = _firestore.collection('users').doc(userId);
    batch.update(userRef, {
      'kycStatus': 'submitted',
      'kycUpdatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<Map<String, dynamic>?> getKycSubmission(String userId) async {
    try {
      final doc = await _firestore.collection('kyc_submissions').doc(userId).get();
      if (doc.exists) {
        return doc.data();
      }
    } catch (e) {
      // Handle error
    }
    return null;
  }
}