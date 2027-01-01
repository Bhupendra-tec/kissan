import 'package:cloud_firestore/cloud_firestore.dart';

/// Persistence boundary for profile image metadata.
abstract class ProfileImageStore {
  Future<Map<String, dynamic>?> readProfile(String uid);

  Future<void> saveProfileImage(String uid, Map<String, dynamic> data);

  Future<void> clearPreviousPublicId(String uid);
}

class FirestoreProfileImageStore implements ProfileImageStore {
  final FirebaseFirestore _firestore;

  FirestoreProfileImageStore({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<Map<String, dynamic>?> readProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  @override
  Future<void> saveProfileImage(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  @override
  Future<void> clearPreviousPublicId(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'previousProfileImagePublicId': FieldValue.delete(),
    });
  }
}