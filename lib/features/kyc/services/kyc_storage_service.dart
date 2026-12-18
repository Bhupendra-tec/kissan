import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kyc_document_model.dart';
import '../../home/screens/main_navigation_screen.dart';

class KycStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> uploadDocument(String userId, String documentKey, File file) async {
    final fileName = file.path.split('/').last;
    // e.g. kyc_documents/user123/citizenship_front/filename.jpg
    final storagePath = 'kyc_documents/$userId/$documentKey/$fileName';

    final ref = _storage.ref().child(storagePath);

    // Determine content type roughly
    final ext = fileName.split('.').last.toLowerCase();
    String contentType = 'application/octet-stream';
    if (ext == 'pdf') contentType = 'application/pdf';
    if (ext == 'jpg' || ext == 'jpeg') contentType = 'image/jpeg';
    if (ext == 'png') contentType = 'image/png';

    final uploadTask = await ref.putFile(
      file,
      SettableMetadata(contentType: contentType),
    );

    return await uploadTask.ref.getDownloadURL(); // While rules say store path, getting URL for preview is fine, but we'll save the path in DB.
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

    // Use a batch to update both the submission document and the user's status safely.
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
}
