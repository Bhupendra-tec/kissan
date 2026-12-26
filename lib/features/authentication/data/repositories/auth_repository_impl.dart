import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';
import '../../../home/screens/main_navigation_screen.dart';
import '../../../../core/exceptions/auth_exceptions.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRepositoryImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Future<AppUserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return AppUserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw AuthException('Failed to get user profile: ${e.toString()}');
    }
  }

  @override
  Future<UserCredential> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String? address,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(fullName);

        final userModel = AppUserModel(
          uid: user.uid,
          fullName: fullName,
          email: email,
          role: role,
          authProvider: 'email',
          emailVerified: user.emailVerified,
          isProfileComplete: true, // or false if address is missing etc.
          accountStatus: 'active',
          kycStatus: 'not_submitted',
        );

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toMap());
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleFirebaseAuthError(e));
    } catch (e) {
      throw AuthException('An unexpected error occurred during registration.');
    }
  }

  @override
  Future<UserCredential> loginWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        final existingProfile = await getUserProfile(user.uid);
        if (existingProfile == null) {
          // Self-heal: If user has Firebase Auth but no Firestore doc (e.g. permission denied earlier)
          final userModel = AppUserModel(
            uid: user.uid,
            fullName: user.displayName ?? 'Kissan User',
            email: user.email ?? email,
            role: null, // Force role selection
            authProvider: 'email',
            emailVerified: user.emailVerified,
            isProfileComplete: false,
            accountStatus: 'active',
            kycStatus: 'not_submitted',
          );
          await _firestore
              .collection('users')
              .doc(user.uid)
              .set(userModel.toMap());
        } else {
          // Update last login
          await _firestore.collection('users').doc(user.uid).update({
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleFirebaseAuthError(e));
    } catch (e) {
      throw AuthException('An unexpected error occurred during login.');
    }
  }

  @override
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User canceled the sign-in

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final user = userCredential.user;

      if (user != null) {
        final existingProfile = await getUserProfile(user.uid);

        if (existingProfile == null) {
          // New Google User
          final userModel = AppUserModel(
            uid: user.uid,
            fullName: user.displayName ?? 'Google User',
            email: user.email ?? '',
            profileImage: user.photoURL,
            role: null, // Role needs to be selected by the user
            authProvider: 'google',
            emailVerified: true,
            isProfileComplete: false,
            accountStatus: 'active',
            kycStatus: 'not_submitted',
          );
          await _firestore
              .collection('users')
              .doc(user.uid)
              .set(userModel.toMap());
        } else {
          // Returning User, just update last login
          await _firestore.collection('users').doc(user.uid).update({
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleFirebaseAuthError(e));
    } catch (e) {
      throw AuthException(
        'An unexpected error occurred during Google Sign-In.',
      );
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _firebaseAuth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleFirebaseAuthError(e));
    } catch (e) {
      throw AuthException('Failed to send verification email.');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleFirebaseAuthError(e));
    } catch (e) {
      throw AuthException('Failed to send password reset email.');
    }
  }

  @override
  Future<void> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null)
        throw AuthException('User not authenticated.');

      // Re-authenticate
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);

      // Update password
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleFirebaseAuthError(e));
    } catch (e) {
      throw AuthException('Failed to update password.');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
    } catch (e) {
      throw AuthException('Failed to logout.');
    }
  }

  @override
  Future<void> updateUserProfile(AppUserModel userModel) async {
    try {
      await _firestore
          .collection('users')
          .doc(userModel.uid)
          .update(userModel.toMap());
    } catch (e) {
      throw AuthException('Failed to update user profile.');
    }
  }

  String _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with that email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'requires-recent-login':
        return 'Please log in again before modifying your password.';
      default:
        return e.message ?? 'An unknown authentication error occurred.';
    }
  }
}
