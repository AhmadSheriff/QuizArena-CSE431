import 'package:flutter/material.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';

/// Temporary splash. Auth replaces this view and removes the route index.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  static const _links = <({String label, String route})>[
    (label: 'Login', route: AppRoutes.login),
    (label: 'Register', route: AppRoutes.register),
    (label: 'Password recovery', route: AppRoutes.recovery),
    (label: 'Home', route: AppRoutes.home),
    (label: 'Game setup', route: AppRoutes.setup),
    (label: 'Question', route: AppRoutes.question),
    (label: 'Results', route: AppRoutes.results),
    (label: 'Leaderboards', route: AppRoutes.boards),
    (label: 'Question packs', route: AppRoutes.packs),
  ];

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Arena')),
      body: ListView(
        padding: EdgeInsets.all(spacing.lg),
        children: [
          Text('Splash placeholder', style: textTheme.headlineSmall),
          SizedBox(height: spacing.sm),
          Text(
            'Auth replaces this screen, including the logo animation. '
            'The links stay only until each screen has its own navigation.',
            style: textTheme.bodyMedium,
          ),
          SizedBox(height: spacing.lg),
          for (final link in _links) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => Navigator.of(context).pushNamed(link.route),
                child: Text(link.label),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
