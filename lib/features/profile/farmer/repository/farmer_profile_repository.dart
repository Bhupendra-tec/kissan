import '../model/farmer_profile_model.dart';

abstract class FarmerProfileRepository {
  String? get currentUid;

  Stream<FarmerProfileModel?> streamProfile(String uid);

  Future<FarmerProfileModel?> fetchProfile(String uid);

  Future<void> updateProfile(String uid, Map<String, dynamic> data);

  Future<String> updateProfileImage(String uid, String imagePath);
}
