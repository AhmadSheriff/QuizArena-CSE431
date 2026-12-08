import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/validation/validators.dart';
import '../repository/auth_repository.dart';
import '../view_model/auth_view_model.dart';
import 'auth_form_frame.dart';

/// Password recovery: the player enters an email and gets a reset link.
class RecoveryView extends StatelessWidget {
  const RecoveryView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(repository: AuthRepository()),
      child: const _RecoveryForm(),
    );
  }
}

class _RecoveryForm extends StatelessWidget {
  const _RecoveryForm();

  Future<void> _onSendPressed(BuildContext context) async {
    final viewModel = context.read<AuthViewModel>();
    final success = await viewModel.sendPasswordReset();
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reset link sent. Check your email.')),
      );
      Navigator.pop(context);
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
        title: 'Password recovery',
        children: [
          Icon(Icons.lock_reset,
              size: spacing.xxl, color: theme.colorScheme.primary),
          SizedBox(height: spacing.sm),
          Text(
            'Enter the email you registered with. '
            'We will send you a link to choose a new password.',
            style: theme.textTheme.bodyLarge,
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
          SizedBox(height: spacing.lg),
          AuthErrorText(message: viewModel.errorMessage),
          FilledButton(
            onPressed: viewModel.isLoading ? null : () => _onSendPressed(context),
            child: Text(viewModel.isLoading ? 'Sending...' : 'Send reset link'),
          ),
          SizedBox(height: spacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, AppRoutes.login),
                child: const Text('Back to login'),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, AppRoutes.register),
                child: const Text('Register'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
