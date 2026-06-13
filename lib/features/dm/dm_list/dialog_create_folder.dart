import 'package:flutter/material.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';

Future<String?> showCreateFolderDialog(BuildContext context) async {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return CreateFolderDialog(parentContext: context);
    },
  );
}

class CreateFolderDialog extends StatefulWidget {
  const CreateFolderDialog({
    super.key,
    required this.parentContext,
  });

  final BuildContext parentContext;

  @override
  State<CreateFolderDialog> createState() => _CreateFolderDialogState();
}

class _CreateFolderDialogState extends State<CreateFolderDialog> {
  late final TextEditingController _controller;

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _controller.addListener(_handleTextChanged);
  }

  void _handleTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (!_canSubmit) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final underline = UnderlineInputBorder(
      borderSide: BorderSide(color: colorScheme.outlineVariant),
    );
    return AlertDialog(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: theme.textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: l10n.chat_folder_create_hint,
          isDense: true,
          border: underline,
          enabledBorder: underline,
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.only(bottom: 10),
        ),
        textInputAction: TextInputAction.done,
        onSubmitted: (_) {
          if (_canSubmit) _submit();
        },
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            MaterialLocalizations.of(widget.parentContext).cancelButtonLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            animationDuration: Duration.zero,
          ),
          onPressed: _canSubmit ? _submit : null,
          child: Text(l10n.chat_folder_create_submit),
        ),
      ],
    );
  }
}
