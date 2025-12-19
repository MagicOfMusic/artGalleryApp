import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../widgets/customTextField.dart';
import '../widgets/customButton.dart';
import '../models/loginModel.dart';
import '../authService.dart';
import '../validation/loginValidator.dart';
import '../providers/userProvider.dart';
import 'register.dart';
import 'home.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late LoginLogic _logic;
  final AuthRepository _authRepository = AuthRepository();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _logic = LoginLogic();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _logic.showCredentialsError = false;
      _isLoading = true;
    });

    try {
      final user = await _authRepository.signIn(
        email: _logic.emailController.text.trim(),
        password: _logic.passwordController.text,
      );

      if (!mounted || user == null) return;

      context.read<UserProvider>().setUser(
        uid: user.uid,
        email: user.email ?? '',
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const GalleryHomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No user found with this email';
          break;
        case 'wrong-password':
          message = 'Wrong password';
          break;
        case 'invalid-email':
          message = 'Invalid email format';
          break;
        case 'invalid-credential':
          message = 'Invalid email or password';
          break;
        default:
          message = 'Login failed. Try again';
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

  void _handleNavigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegistrationScreen()),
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
                  'Welcome back! Please login.',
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
                    if (!LoginValidator.isValidEmail(value)) {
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
                  text: 'Login',
                  onPressed: _handleLogin,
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
                        text: "Don't have an account? ",
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      TextSpan(
                        text: 'Register',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = _handleNavigateToRegister,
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