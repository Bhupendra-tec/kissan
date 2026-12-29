import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../presentation/providers/auth_provider.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';
import 'auth_wrapper.dart';
import '../../home/screens/main_navigation_screen.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return AuthBackground(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Login',
            style: TextStyle(fontSize: 38, color: Color(0xFF333333)),
          ),

          const SizedBox(height: 30),

          AuthTextField(
            hint: 'Email',
            keyboardType: TextInputType.emailAddress,
            controller: _emailCtrl,
          ),

          const SizedBox(height: 18),

          AuthTextField(
            hint: 'Password',
            obscureText: true,
            controller: _passwordCtrl,
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      final email = _emailCtrl.text.trim();
                      final password = _passwordCtrl.text.trim();

                      if (email.isEmpty || password.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill all fields'),
                          ),
                        );
                        return;
                      }

                       final success = await auth.login(email, password);
                       if (success && context.mounted) {
                         final user = auth.appUser;
                         if (user != null &&
                             user.role != null &&
                             user.isProfileComplete) {
                           Navigator.pushAndRemoveUntil(
                             context,
                             MaterialPageRoute(
                               builder: (_) => MainNavigationScreen(
                                 userRole: user.role,
                                 userName: user.fullName,
                               ),
                             ),
                             (route) => false,
                           );
                         } else {
                           Navigator.pushAndRemoveUntil(
                             context,
                             MaterialPageRoute(
                               builder: (_) => const AuthWrapper(),
                             ),
                             (route) => false,
                           );
                         }
                       } else if (context.mounted && auth.errorMessage != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(auth.errorMessage!)),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0798F5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: auth.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Login', style: TextStyle(fontSize: 19)),
            ),
          ),

          const SizedBox(height: 18),

          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
              );
            },
            child: const Text(
              'Forgot password?',
              style: TextStyle(color: Colors.blue, fontSize: 17),
            ),
          ),

          const SizedBox(height: 24),

          const _OrDivider(),

          const SizedBox(height: 28),

          GoogleAuthButton(
            text: 'Continue with Google',
            onPressed: auth.isLoading
                ? null
                : () {
                    auth.signInWithGoogle().then((success) {
                      if (success && context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AuthWrapper(),
                          ),
                          (route) => false,
                        );
                      } else if (context.mounted && auth.errorMessage != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(auth.errorMessage!)),
                        );
                      }
                    });
                  },
          ),

          const SizedBox(height: 18),

          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupScreen()),
              );
            },
            child: const Text('New to Kissan? Create an account'),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: Colors.black, thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Text('or', style: TextStyle(fontSize: 19)),
        ),
        Expanded(child: Divider(color: Colors.black, thickness: 1)),
      ],
    );
  }
}
