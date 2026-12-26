import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../presentation/providers/auth_provider.dart';
import 'login_screen.dart';
import 'role_selection_screen.dart';
import '../../home/screens/main_navigation_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF15963F)),
            ),
          );
        }

        final firebaseUser = auth.firebaseUser;
        final appUser = auth.appUser;

        if (firebaseUser == null) {
          return const LoginScreen();
        }

        // We have a firebase user, but firestore user might be loading
        if (appUser == null) {
          return const LoginScreen();
        }

        // Email Verification check (if registered via email)
        // NOTE: Temporarily bypassed to allow users to directly access their dashboards.
        // if (appUser.authProvider == 'email' && !appUser.emailVerified) {
        //   return const EmailVerificationScreen();
        // }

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
