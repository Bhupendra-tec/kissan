import '../model/logistics_profile_model.dart';

abstract class LogisticsProfileRepository {
  String? get currentUid;

  Stream<LogisticsProfileModel?> streamProfile(String uid);

  Future<LogisticsProfileModel?> fetchProfile(String uid);

  Future<void> updateProfile(String uid, Map<String, dynamic> data);

  Future<String> updateProfileImage(String uid, String imagePath);
}
