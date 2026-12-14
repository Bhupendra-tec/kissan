import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/wholesaler_profile_model.dart';

class WholesalerProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  WholesalerProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  String? get currentUid => _firebaseAuth.currentUser?.uid;

  /// Stream real-time profile updates for the given UID
  Stream<WholesalerProfileModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return WholesalerProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  /// Fetch profile once
  Future<WholesalerProfileModel?> fetchProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return WholesalerProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch wholesaler profile: $e');
    }
  }

  /// Update profile data in Firestore
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update wholesaler profile: $e');
    }
  }

  /// Update profile image path/URL
  Future<void> updateProfileImage(String uid, String imagePath) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'profileImage': imagePath,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update profile image: $e');
    }
  }
}
