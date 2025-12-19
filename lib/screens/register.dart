import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../widgets/customTextField.dart';
import '../widgets/customButton.dart';
import '../models/registrationModel.dart';
import '../authService.dart';
import '../validation/registrationValidator.dart';
import '../providers/userProvider.dart';
import 'login.dart';
import 'home.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  late RegistrationLogic _logic;
  final AuthRepository _authRepository = AuthRepository();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _logic = RegistrationLogic();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _logic.showCredentialsError = false;
      _isLoading = true;
    });

    try {
      // Реєструємо користувача в Firebase
      final user = await _authRepository.signUp(
        email: _logic.emailController.text.trim(),
        password: _logic.passwordController.text,
      );

      if (!mounted || user == null) return;

      // Зберігаємо UID та email у Provider
      context.read<UserProvider>().setUser(
        uid: user.uid,
        email: user.email ?? '',
      );

      // Переходимо на головний екран
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const GalleryHomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already in use';
          break;
        case 'invalid-email':
          message = 'Invalid email format';
          break;
        default:
          message = 'Registration failed. Try again';
      }
      if (!mounted) return;
      setState(() {
        _logic.showCredentialsError = true;
        _logic.errorText = message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _logic.showCredentialsError = true;
        _logic.errorText = 'Something went wrong';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleNavigateToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF7c5cdb),
                  ),
                  child: const Icon(
                    Icons.palette,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),

                const Text(
                  'Art Gallery',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Create an account to get started.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 40),

                // Email
                CustomTextField(
                  controller: _logic.emailController,
                  hintText: 'Email',
                  icon: Icons.mail_outline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    }
                    if (!RegistrationValidator.isValidEmail(value)) {
                      return 'Invalid email format';
                    }
                    return null;
                  },
                  onChanged: (_) {
                    if (_logic.showCredentialsError) {
                      setState(() => _logic.showCredentialsError = false);
                    }
                  },
                ),
                const SizedBox(height: 24),

                // Password
                CustomTextField(
                  controller: _logic.passwordController,
                  hintText: 'Password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  showPassword: _logic.showPassword,
                  onPasswordToggle: () {
                    setState(() {
                      _logic.showPassword = !_logic.showPassword;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    if (!RegistrationValidator.isValidPassword(value)) {
                      return 'Minimum 6 characters';
                    }
                    return null;
                  },
                  onChanged: (_) {
                    if (_logic.showCredentialsError) {
                      setState(() => _logic.showCredentialsError = false);
                    }
                  },
                ),

                // Firebase errors
                if (_logic.showCredentialsError)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, left: 16),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        _logic.errorText,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                CustomButton(
                  text: 'Register',
                  onPressed: _handleRegister,
                ),

                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: CircularProgressIndicator(
                      color: Color(0xFF7c5cdb),
                    ),
                  ),

                const SizedBox(height: 24),

                RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      TextSpan(
                        text: 'Login',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = _handleNavigateToLogin,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}