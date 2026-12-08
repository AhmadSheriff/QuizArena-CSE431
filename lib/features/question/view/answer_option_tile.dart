import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../view_model/question_view_model.dart';

class AnswerOptionTile extends StatelessWidget {
  const AnswerOptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = theme.cardTheme.shape;

    final (background, foreground, icon) = switch (state) {
      OptionState.correct => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          Icons.check_circle,
        ),
      OptionState.wrong => (
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.cancel,
        ),
      OptionState.faded || OptionState.hidden => (
          scheme.surfaceContainerLow,
          scheme.onSurface.withValues(alpha: 0.38),
          null,
        ),
      OptionState.idle => (
          scheme.surfaceContainerHighest,
          scheme.onSurface,
          null,
        ),
    };

    final hidden = state == OptionState.hidden;

    return Semantics(
      button: true,
      enabled: state == OptionState.idle,
      label: 'Option $letter, $text',
      child: Material(
        color: background,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: state == OptionState.idle ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.md,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      hidden ? scheme.surfaceContainerHighest : scheme.primary,
                  foregroundColor:
                      hidden ? foreground : scheme.onPrimary,
                  child: Text(letter),
                ),
                SizedBox(width: spacing.md),
                Expanded(
                  child: Text(
                    hidden ? 'Removed by 50/50' : text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: foreground,
                      fontStyle: hidden ? FontStyle.italic : null,
                    ),
                  ),
                ),
                if (icon != null) ...[
                  SizedBox(width: spacing.sm),
                  Icon(icon, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
