import 'package:flutter/material.dart';

/// Primary (+ optional secondary) action block for onboarding steps inside [CreateStepWidget].
class CreateUserStepFooter extends StatelessWidget {
  const CreateUserStepFooter({
    super.key,
    required this.theme,
    required this.colorScheme,
    required this.primaryLabel,
    required this.onPrimary,
    this.showSubmitting = false,
    this.secondaryLabel,
    this.onSecondary,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool showSubmitting;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final viewInsetBottom = MediaQuery.viewInsetsOf(context).bottom;
    final paddingBottom = viewInsetBottom > 0
        ? 16.0
        : 24.0 + MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: paddingBottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 51,
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  (showSubmitting || onPrimary == null) ? null : onPrimary,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary.withValues(alpha: 0.90),
                disabledBackgroundColor:
                    colorScheme.onSurface.withValues(alpha: 0.12),
                disabledForegroundColor:
                    colorScheme.onSurface.withValues(alpha: 0.38),
                foregroundColor: colorScheme.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: showSubmitting
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : Text(
                      primaryLabel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
            ),
          ),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: onSecondary,
                child: Text(
                  secondaryLabel!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
