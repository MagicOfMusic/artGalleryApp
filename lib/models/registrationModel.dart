import 'package:flutter/material.dart';
import '../validation/registrationValidator.dart';

class RegistrationLogic {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool showEmailError = false;
  bool showPasswordError = false;
  bool showPassword = false;
  bool showCredentialsError = false;
  String errorText = '';

  bool validateAndRegister() {
    showEmailError = emailController.text.isEmpty ||
        !RegistrationValidator.isValidEmail(emailController.text);
    showPasswordError = passwordController.text.isEmpty ||
        !RegistrationValidator.isValidPassword(passwordController.text);

    return !showEmailError && !showPasswordError;
  }

  void clearErrors() {
    showEmailError = false;
    showPasswordError = false;
    showCredentialsError = false;
    errorText = '';
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
  }
}
