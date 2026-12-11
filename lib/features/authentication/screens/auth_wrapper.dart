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
        if (auth.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF15963F))));
        }

        final firebaseUser = auth.firebaseUser;
        final appUser = auth.appUser;

        if (firebaseUser == null) {
          return const WelcomeScreen();
        }

        // We have a firebase user, but firestore user might be loading
        if (appUser == null) {
          // If auth is not loading but appUser is still null, it means 
          // the Firestore fetch failed (e.g. broken old session or security rule rejection).
          // We trigger logout in the AuthProvider stream listener, but until it resolves,
          // we can just render the welcome screen to break the infinite rendering loop.
          return const WelcomeScreen();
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
