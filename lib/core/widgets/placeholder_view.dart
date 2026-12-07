import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Temporary screen body. The feature owner replaces this widget's caller
/// with the real layout and deletes the placeholder.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({
    super.key,
    required this.title,
    required this.owner,
  });

  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Text(
          '$owner replaces this view.',
          style: textTheme.bodyLarge,
        ),
      ),
    );
  }
}
