import 'package:flutter/material.dart';

class CreateActionMenuItem extends StatelessWidget {
  const CreateActionMenuItem({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        const SizedBox(width: 8),
        Icon(
          icon,
          opticalSize: 24,
          size: 24,
          weight: 400,
          fill: 1,
          color: colorScheme.onSurface,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w400,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
