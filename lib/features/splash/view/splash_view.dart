import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';

/// First screen: the logo grows in, the title fades in, then the app
/// moves on to the login screen.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  /// How long the splash stays before opening login.
  static const displayTime = Duration(milliseconds: 2500);

  @override
  State<SplashView> createState() => _SplashViewState();
}

// SingleTickerProviderStateMixin gives the AnimationController its "vsync",
// a clock that ticks once per frame.
class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    // elasticOut makes the logo overshoot a little, then settle.
    _logoScale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();

    _timer = Timer(SplashView.displayTime, _openLogin);
  }

  void _openLogin() {
    if (!mounted) {
      return;
    }
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _logoScale,
              child: Icon(
                Icons.quiz,
                size: spacing.xxl * 2,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: spacing.md),
            FadeTransition(
              opacity: _controller,
              child: Column(
                children: [
                  Text('Quiz Arena', style: theme.textTheme.headlineMedium),
                  SizedBox(height: spacing.xs),
                  Text('Trivia Challenge Platform',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            SizedBox(height: spacing.lg),
            SizedBox(
              width: spacing.xxl * 3,
              child: const LinearProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  }
}
