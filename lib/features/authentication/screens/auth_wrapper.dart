import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../presentation/providers/auth_provider.dart';
import 'welcome_screen.dart';
import 'email_verification_screen.dart';
import 'role_selection_screen.dart';
import '../../home/screens/main_navigation_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isLoading && auth.firebaseUser == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final firebaseUser = auth.firebaseUser;
        final appUser = auth.appUser;

        if (firebaseUser == null) {
          return const WelcomeScreen();
        }

        // We have a firebase user, but firestore user might be loading
        if (appUser == null) {
          // Can show loading or splash while fetching user profile
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        // Email Verification check (if registered via email)
        if (appUser.authProvider == 'email' && !appUser.emailVerified) {
          return const EmailVerificationScreen();
        }

        // Role Selection check (if google sign in and role is null)
        if (appUser.role == null || !appUser.isProfileComplete) {
          return const RoleSelectionScreen();
        }

        // Fully authenticated and verified and profiled
        return MainNavigationScreen(
          userRole: appUser.role,
          userName: appUser.fullName,
        );
      },
    );
  }
}
