import '../model/wholesaler_profile_model.dart';

abstract class WholesalerProfileRepository {
  String? get currentUid;

  Stream<WholesalerProfileModel?> streamProfile(String uid);

  Future<WholesalerProfileModel?> fetchProfile(String uid);

  Future<void> updateProfile(String uid, Map<String, dynamic> data);

  Future<String> updateProfileImage(String uid, String imagePath);
}
