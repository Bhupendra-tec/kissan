import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../presentation/providers/auth_provider.dart';
import 'login_screen.dart';
import 'auth_wrapper.dart';
import '../../home/screens/main_navigation_screen.dart';
import '../widgets/auth_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // UserRole is defined in main_navigation_screen.dart
  UserRole? selectedRole;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _addressCtrl.dispose();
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
            'Sign Up',
            style: TextStyle(fontSize: 38, color: Color(0xFF333333)),
          ),

          const SizedBox(height: 28),

          AuthTextField(hint: 'Name', controller: _nameCtrl),

          const SizedBox(height: 16),

          AuthTextField(
            hint: 'Email',
            keyboardType: TextInputType.emailAddress,
            controller: _emailCtrl,
          ),

          const SizedBox(height: 16),

          AuthTextField(
            hint: 'Password',
            obscureText: true,
            controller: _passwordCtrl,
          ),

          const SizedBox(height: 16),

          AuthTextField(hint: 'Address', controller: _addressCtrl),

          const SizedBox(height: 16),

          // User role dropdown
          DropdownButtonFormField<UserRole>(
            initialValue: selectedRole,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Select Your Role',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFFD0D7E2),
                  width: 1.4,
                ),
              ),
            ),
            items: UserRole.values.map((role) {
              return DropdownMenuItem<UserRole>(
                value: role,
                child: Text(role.label, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedRole = value;
              });
            },
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      final role = selectedRole;
                      final name = _nameCtrl.text.trim();
                      final email = _emailCtrl.text.trim();
                      final password = _passwordCtrl.text.trim();
                      final address = _addressCtrl.text.trim();

                      if (role == null ||
                          name.isEmpty ||
                          email.isEmpty ||
                          password.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please fill all required fields and select a role.',
                            ),
                          ),
                        );
                        return;
                      }

                      final success = await auth.register(
                        fullName: name,
                        email: email,
                        password: password,
                        role: role,
                        address: address,
                      );

                      if (!context.mounted) return;

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Registration successful! Welcome to Kissan.',
                            ),
                            backgroundColor: Color(0xFF15963F),
                            duration: Duration(seconds: 3),
                          ),
                        );

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AuthWrapper(),
                          ),
                          (route) => false,
                        );
                      } else if (auth.errorMessage != null) {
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
                  : const Text('Sign up', style: TextStyle(fontSize: 19)),
            ),
          ),

          const SizedBox(height: 24),

          const _SignupOrDivider(),

          const SizedBox(height: 26),

          GoogleAuthButton(
            text: 'Sign Up with Google',
            onPressed: auth.isLoading
                ? null
                : () {
                    auth.signInWithGoogle().then((success) {
                      if (!context.mounted) return;
                      if (success) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AuthWrapper(),
                          ),
                          (route) => false,
                        );
                      } else if (auth.errorMessage != null) {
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
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text('Already have an account? Login'),
          ),
        ],
      ),
    );
  }
}

class _SignupOrDivider extends StatelessWidget {
  const _SignupOrDivider();

  @override
  Widget build(BuildContext context) {
    return const Text('or');
  }
}
