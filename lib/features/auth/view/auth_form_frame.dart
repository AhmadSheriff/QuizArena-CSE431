import 'package:flutter/material.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';

/// Page frame shared by login, register and recovery.
///
/// Phone portrait: the form fills the width.
/// Tablet or landscape: the same form, centred, limited to [formMaxWidth].
/// The widget tree is the same in both layouts, so nothing is rebuilt
/// from scratch on rotation.
class AuthFormFrame extends StatelessWidget {
  const AuthFormFrame({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final maxWidth = context.isWide ? formMaxWidth : double.infinity;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.all(spacing.lg),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Red error line under a form, shown only when [message] is not null.
class AuthErrorText extends StatelessWidget {
  const AuthErrorText({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.of(context).sm),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.error),
      ),
    );
  }
}
