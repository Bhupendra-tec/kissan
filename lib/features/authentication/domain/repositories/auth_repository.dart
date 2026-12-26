import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/app_user_model.dart';
import '../../../home/screens/main_navigation_screen.dart';

abstract class AuthRepository {
  Stream<User?> get authStateChanges;
  User? get currentUser;

  Future<AppUserModel?> getUserProfile(String uid);

  Future<UserCredential> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String? address,
  });

  Future<UserCredential> loginWithEmailAndPassword(
    String email,
    String password,
  );

  Future<UserCredential?> signInWithGoogle();

  Future<void> sendEmailVerification();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> updatePassword(String currentPassword, String newPassword);

  Future<void> logout();

  Future<void> updateUserProfile(AppUserModel userModel);
}
