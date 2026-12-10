# Kissan Authentication Setup & Security Guidelines

## 1. Firebase Authentication & Google Sign-In Setup
- **Email & Password Authentication**: Enabled in Firebase Console. It utilizes `FirebaseAuth.instance.createUserWithEmailAndPassword` for secure user generation.
- **Google Sign-In**: Integrated using the `google_sign_in` plugin alongside Firebase. The configuration is handled natively through `google-services.json` (Android) and `GoogleService-Info.plist` (iOS). 

## 2. Firestore Database Integration
- **Users Collection**: `users/{uid}` stores profile properties and user roles (`farmer`, `buyer`, `wholesaler`, `vet`, `logisticProvider`).
- **Profile Completion Check**: Application restricts access unless the user finishes setting up their profile (via `RoleSelectionScreen`).

## 3. Email Verification & Password Recovery
- Registration routes users to an **Email Verification Screen** which polls their `emailVerified` Firebase status. Users cannot bypass this to reach protected dashboards.
- Users can trigger native Firebase password recovery mechanisms from the **Forgot Password Screen**. 
- Existing users can securely update their passwords from the settings/profile screen, which enforces a mandatory re-authentication check.

## 4. State Management and Navigation Guards
- **Provider Architecture**: Implemented a global `AuthProvider` (`ChangeNotifier`) that wraps the app in an `AuthWrapper`.
- **Navigation Flow**:
  1. `WelcomeScreen` (if unauthenticated).
  2. `EmailVerificationScreen` (if email not verified).
  3. `RoleSelectionScreen` (if profile incomplete, e.g., missing Role from Google Sign-In).
  4. `MainNavigationScreen` (Role-specific dashboards on successful auth).

## 5. Security Checklist & Configuration
- **DO NOT** commit `.env` or tracking `.json`/`.plist` configurations files into Git. (Done via `.gitignore`).
- Passwords are **never** stored in Firestore; identity management is strictly delegated to Firebase Auth.

## 6. How to Test
1. Run application: `flutter run`
2. **Register**: Attempt a signup -> Observe the Firebase Verification screen -> Manually verify via email -> Set up a mock account.
3. **Login**: Login with the newly registered user -> Observe dashboard assignment based on role.
4. **Google Sign-In**: Click "Sign up with Google" -> Complete Role Selection -> Land on assigned dashboard.
5. **Change/Forgot Password**: Ensure error states (short passwords, invalid emails) throw readable UI popups.