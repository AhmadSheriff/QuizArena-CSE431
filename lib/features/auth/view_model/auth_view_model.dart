import 'package:flutter/material.dart';

import '../repository/auth_repository.dart';

/// State for the login, register and recovery forms.
///
/// The text controllers live here (not inside the widgets) so typed text
/// stays when the phone rotates.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this.repository});

  final AuthRepository repository;

  /// Lets the view-model ask the form to run every field's validator.
  final formKey = GlobalKey<FormState>();

  final nicknameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool hidePassword = true;
  String? errorMessage;

  void togglePasswordVisibility() {
    hidePassword = !hidePassword;
    notifyListeners();
  }

  /// Validator for the "confirm password" field.
  String? validateConfirmPassword(String? value) {
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<bool> login() {
    return _submit(() => repository.login(
          emailController.text.trim(),
          passwordController.text,
        ));
  }

  Future<bool> register() {
    return _submit(() => repository.register(
          nickname: nicknameController.text,
          email: emailController.text.trim(),
          password: passwordController.text,
        ));
  }

  Future<bool> sendPasswordReset() {
    return _submit(
        () => repository.sendPasswordReset(emailController.text.trim()));
  }

  /// Shared steps for every button:
  /// 1. check the form, 2. show loading, 3. call the repository,
  /// 4. show the error if there is one. Returns true on success.
  Future<bool> _submit(Future<String?> Function() action) async {
    final form = formKey.currentState;
    if (form == null || !form.validate()) {
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final error = await action();

    isLoading = false;
    errorMessage = error;
    notifyListeners();
    return error == null;
  }

  @override
  void dispose() {
    nicknameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
