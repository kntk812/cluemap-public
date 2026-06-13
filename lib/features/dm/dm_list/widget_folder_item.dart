import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class FolderListItem extends StatelessWidget {
  const FolderListItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onLongPress,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      leading: CircleAvatar(
        backgroundColor: colorScheme.secondaryContainer,
        child: Icon(
          Symbols.folder_rounded,
          fill: 1,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
      title: Text(title, style: theme.textTheme.titleSmall),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Symbols.chevron_right_rounded,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
