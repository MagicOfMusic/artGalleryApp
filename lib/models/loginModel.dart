import 'package:flutter/material.dart';

class LoginLogic {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool showPassword = false;
  bool showCredentialsError = false;

  String errorText = 'Invalid email or password';

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
  }
}