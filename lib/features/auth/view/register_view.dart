import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/validation/validators.dart';
import '../repository/auth_repository.dart';
import '../view_model/auth_view_model.dart';
import 'auth_form_frame.dart';

/// Registration screen: nickname, email, password and confirmation.
class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(repository: AuthRepository()),
      child: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm();

  Future<void> _onRegisterPressed(BuildContext context) async {
    final viewModel = context.read<AuthViewModel>();
    final success = await viewModel.register();
    if (success && context.mounted) {
      // Remove login/register from the back stack: the player is signed in.
      Navigator.pushNamedAndRemoveUntil(
          context, AppRoutes.home, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final spacing = AppSpacing.of(context);

    return Form(
      key: viewModel.formKey,
      child: AuthFormFrame(
        title: 'Register',
        children: [
          TextFormField(
            controller: viewModel.nicknameController,
            maxLength: 15,
            decoration: const InputDecoration(
              labelText: 'Nickname',
              helperText: '3 to 15 characters, shown on leaderboards',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: Validators.nickname,
          ),
          SizedBox(height: spacing.sm),
          TextFormField(
            controller: viewModel.emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: Validators.email,
          ),
          SizedBox(height: spacing.md),
          TextFormField(
            controller: viewModel.passwordController,
            obscureText: viewModel.hidePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: 'Show or hide password',
                icon: Icon(viewModel.hidePassword
                    ? Icons.visibility
                    : Icons.visibility_off),
                onPressed: viewModel.togglePasswordVisibility,
              ),
            ),
            validator: Validators.password,
          ),
          SizedBox(height: spacing.md),
          TextFormField(
            controller: viewModel.confirmPasswordController,
            obscureText: viewModel.hidePassword,
            decoration: const InputDecoration(
              labelText: 'Confirm password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            validator: viewModel.validateConfirmPassword,
          ),
          SizedBox(height: spacing.lg),
          AuthErrorText(message: viewModel.errorMessage),
          FilledButton(
            onPressed:
                viewModel.isLoading ? null : () => _onRegisterPressed(context),
            child: Text(
                viewModel.isLoading ? 'Creating account...' : 'Create account'),
          ),
          SizedBox(height: spacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Already have an account?'),
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, AppRoutes.login),
                child: const Text('Login'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
