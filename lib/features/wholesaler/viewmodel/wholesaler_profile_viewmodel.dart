import 'dart:async';
import 'package:flutter/foundation.dart';
import '../model/wholesaler_profile_model.dart';
import '../repository/wholesaler_profile_repository.dart';

class WholesalerProfileViewModel extends ChangeNotifier {
  final WholesalerProfileRepository _repository;

  WholesalerProfileModel? _profile;
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<WholesalerProfileModel?>? _subscription;

  WholesalerProfileViewModel({WholesalerProfileRepository? repository})
      : _repository = repository ?? WholesalerProfileRepository() {
    _init();
  }

  WholesalerProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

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

    _subscription = _repository.streamProfile(uid).listen(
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

  Future<void> updateProfileData(Map<String, dynamic> data) async {
    final uid = _repository.currentUid;
    if (uid == null) return;

    try {
      _isLoading = true;
      notifyListeners();
      await _repository.updateProfile(uid, data);
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProfileImage(String imagePath) async {
    final uid = _repository.currentUid;
    if (uid == null) return;

    try {
      await _repository.updateProfileImage(uid, imagePath);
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
