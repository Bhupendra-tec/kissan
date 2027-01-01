import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/logistics_profile_model.dart';
import 'logistics_profile_repository.dart';
import '../../../../core/services/profile_image_service.dart';

class LogisticsProfileRepositoryImpl implements LogisticsProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  LogisticsProfileRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _firebaseAuth.currentUser?.uid;

  @override
  Stream<LogisticsProfileModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return LogisticsProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  @override
  Future<LogisticsProfileModel?> fetchProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return LogisticsProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch logistics profile: $e');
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
      throw Exception('Failed to update logistics profile: $e');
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
