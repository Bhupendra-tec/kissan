import '../model/expert_profile_model.dart';

abstract class ExpertProfileRepository {
  String? get currentUid;

  Stream<ExpertProfileModel?> streamProfile(String uid);

  Future<ExpertProfileModel?> fetchProfile(String uid);

  Future<void> updateProfile(String uid, Map<String, dynamic> data);

  Future<String> updateProfileImage(String uid, String imagePath);
}
