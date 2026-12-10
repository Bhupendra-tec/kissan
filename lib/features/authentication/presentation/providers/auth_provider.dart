import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/app_user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../home/screens/main_navigation_screen.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  User? _firebaseUser;
  AppUserModel? _appUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepositoryImpl() {
    _init();
  }

  User? get firebaseUser => _firebaseUser;
  AppUserModel? get appUser => _appUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _init() {
    _authRepository.authStateChanges.listen((User? user) async {
      _firebaseUser = user;
      if (user != null) {
        await _fetchAppUser(user.uid);
      } else {
        _appUser = null;
      }
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _fetchAppUser(String uid) async {
    try {
      _appUser = await _authRepository.getUserProfile(uid);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String? address,
  }) async {
    _setLoading(true);
    clearError();
    try {
      await _authRepository.registerWithEmailAndPassword(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
        address: address,
      );

      // Optionally send email verification here
      await _authRepository.sendEmailVerification();

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    clearError();
    try {
      await _authRepository.loginWithEmailAndPassword(email, password);
      // _fetchAppUser is called via the stream listener, but we can wait for it here if needed
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    clearError();
    try {
      final credential = await _authRepository.signInWithGoogle();
      _setLoading(false);
      return credential != null;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    clearError();
    try {
      await _authRepository.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendEmailVerification() async {
    _setLoading(true);
    clearError();
    try {
      await _authRepository.sendEmailVerification();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> reloadUser() async {
    if (_firebaseUser != null) {
      await _firebaseUser!.reload();
      _firebaseUser = FirebaseAuth.instance.currentUser;
      if (_appUser != null) {
        // Update local emailVerified status if changed
        if (_appUser!.emailVerified != _firebaseUser!.emailVerified) {
          _appUser = _appUser!.copyWith(emailVerified: _firebaseUser!.emailVerified);
          await _authRepository.updateUserProfile(_appUser!);
        }
      }
      notifyListeners();
    }
  }

  Future<bool> completeProfileWithRole(UserRole role) async {
    if (_appUser != null) {
      _setLoading(true);
      try {
        _appUser = _appUser!.copyWith(role: role, isProfileComplete: true);
        await _authRepository.updateUserProfile(_appUser!);
        _setLoading(false);
        return true;
      } catch (e) {
        _setError(e.toString());
        _setLoading(false);
        return false;
      }
    }
    return false;
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authRepository.logout();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updatePassword(String currentPassword, String newPassword) async {
    _setLoading(true);
    clearError();
    try {
      await _authRepository.updatePassword(currentPassword, newPassword);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}
