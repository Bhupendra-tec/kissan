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
  bool _isLoading = true;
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
        _isLoading = true;
        notifyListeners();
        try {
          await _fetchAppUser(user.uid);
          // Removed the automatic logout here because it conflicts with the registration
          // flow (where the stream fires before the Firestore document is fully created).
        } finally {
          _isLoading = false;
          notifyListeners();
        }
      } else {
        _appUser = null;
        _firebaseUser = null;
        _isLoading = false;
        notifyListeners();
      }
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

      // We need to re-fetch the user profile right after registration
      // because the _init() listener might have fired too early before the doc was created.
      if (_firebaseUser != null) {
        await _fetchAppUser(_firebaseUser!.uid);
      }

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

       _firebaseUser = FirebaseAuth.instance.currentUser;

       // We must explicitly fetch the user again, because the 'self-heal' mechanism
       // in loginWithEmailAndPassword might have just created the Firestore document,
       // and the stream listener would have missed it.
       if (_firebaseUser != null) {
         await _fetchAppUser(_firebaseUser!.uid);
       } else if (FirebaseAuth.instance.currentUser != null) {
         _firebaseUser = FirebaseAuth.instance.currentUser;
         await _fetchAppUser(FirebaseAuth.instance.currentUser!.uid);
       }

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
          _appUser = _appUser!.copyWith(
            emailVerified: _firebaseUser!.emailVerified,
          );
          await _authRepository.updateUserProfile(_appUser!);
        }
        // Re-fetch user profile from Firestore to get updated KYC status
        await _fetchAppUser(_firebaseUser!.uid);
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

  Future<bool> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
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
