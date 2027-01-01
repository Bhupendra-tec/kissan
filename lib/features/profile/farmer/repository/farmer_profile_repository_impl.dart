import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/farmer_profile_model.dart';
import 'farmer_profile_repository.dart';
import '../../../../core/services/profile_image_service.dart';

class FarmerProfileRepositoryImpl implements FarmerProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  FarmerProfileRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _firebaseAuth.currentUser?.uid;

  @override
  Stream<FarmerProfileModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return FarmerProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  @override
  Future<FarmerProfileModel?> fetchProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return FarmerProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch farmer profile: $e');
    }
  }

  @override
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update farmer profile: $e');
    }
  }

  @override
  Future<String> updateProfileImage(String uid, String imagePath) async {
    try {
      final service = ProfileImageService();
      return await service.uploadAndSaveProfileImage(File(imagePath), uid);
    } catch (e) {
      throw Exception('Failed to update profile image: $e');
    }
  }
}
