import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/wholesaler_profile_model.dart';
import '../repository/wholesaler_profile_repository.dart';
import '../repository/wholesaler_profile_repository_impl.dart';

class WholesalerProfileViewModel extends ChangeNotifier {
  final WholesalerProfileRepository _repository;

  WholesalerProfileModel? _profile;
  bool _isLoading = true;
  String? _errorMessage;
  int _profileImageVersion = 0;
  StreamSubscription<WholesalerProfileModel?>? _subscription;

  WholesalerProfileViewModel({WholesalerProfileRepository? repository})
    : _repository = repository ?? WholesalerProfileRepositoryImpl() {
    _init();
  }

  WholesalerProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get profileImageVersion => _profileImageVersion;

  void _init() {
    final uid = _repository.currentUid;
    if (uid == null) {
      _isLoading = false;
      _errorMessage = 'No authenticated user found.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _subscription = _repository
        .streamProfile(uid)
        .listen(
          (profileModel) {
            _profile = profileModel;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            _isLoading = false;
            _errorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  Future<bool> updateProfileData(Map<String, dynamic> data) async {
    final uid = _repository.currentUid;
    if (uid == null) return false;

    try {
      _errorMessage = null;
      await _repository.updateProfile(uid, data);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfileImage(String imagePath) async {
    final uid = _repository.currentUid;
    if (uid == null) return false;

    try {
      _errorMessage = null;
      final url = await _repository.updateProfileImage(uid, imagePath);
      await refreshProfile();
      if (_profile != null) {
        final p = _profile!;
        _profile = p.copyWith(profileImage: url, profileImageUrl: url);
      }
      _profileImageVersion++;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    final uid = _repository.currentUid;
    if (uid == null) return;
    try {
      final profile = await _repository.fetchProfile(uid);
      _profile = profile;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
