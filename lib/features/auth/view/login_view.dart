import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/validation/validators.dart';
import '../repository/auth_repository.dart';
import '../view_model/auth_view_model.dart';
import 'auth_form_frame.dart';

/// Login screen: email, password, guest mode, and links to the other forms.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    // The view-model is created once for this page and kept on rotation.
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(repository: AuthRepository()),
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm();

  Future<void> _onLoginPressed(BuildContext context) async {
    final viewModel = context.read<AuthViewModel>();
    final success = await viewModel.login();
    if (success && context.mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);

    return Form(
      key: viewModel.formKey,
      child: AuthFormFrame(
        title: 'Login',
        children: [
          Icon(Icons.quiz, size: spacing.xxl, color: theme.colorScheme.primary),
          SizedBox(height: spacing.sm),
          Text(
            'Welcome back',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.lg),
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.recovery),
              child: const Text('Forgot password?'),
            ),
          ),
          AuthErrorText(message: viewModel.errorMessage),
          FilledButton(
            onPressed:
                viewModel.isLoading ? null : () => _onLoginPressed(context),
            child: Text(viewModel.isLoading ? 'Signing in...' : 'Login'),
          ),
          SizedBox(height: spacing.sm),
          OutlinedButton.icon(
            icon: const Icon(Icons.person_outline),
            label: const Text('Continue as guest'),
            onPressed: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.home),
          ),
          SizedBox(height: spacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('No account yet?'),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.register),
                child: const Text('Register'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
