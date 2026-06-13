import 'package:cluemap/features/auth/create_user/widgets/widget_create_step.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class CreateUserStep1Name extends StatefulWidget {
  const CreateUserStep1Name({
    super.key,
    required this.isActive,
    required this.animateEntrance,
    required this.name,
    required this.maxLength,
    required this.validate,
    required this.onNameChanged,
    required this.errorRevealCount,
    this.footer,
  });

  final Widget? footer;

  final bool isActive;
  final bool animateEntrance;
  final String name;
  final int maxLength;
  final String? Function(String value) validate;
  final ValueChanged<String> onNameChanged;

  /// Incremented by parent when user taps Next while invalid — shows errors.
  final int errorRevealCount;

  @override
  State<CreateUserStep1Name> createState() => _CreateUserStep1NameState();
}

class _CreateUserStep1NameState extends State<CreateUserStep1Name> {
  bool _touched = false;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name);
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant CreateUserStep1Name oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorRevealCount != oldWidget.errorRevealCount) {
      setState(() => _touched = true);
      _focusNode.requestFocus();
    }
    if (_controller.text != widget.name) {
      _controller.value = TextEditingValue(
        text: widget.name,
        selection: TextSelection.collapsed(offset: widget.name.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final errorText = _touched ? widget.validate(_controller.text) : null;

    return CreateStepWidget(
      isActive: widget.isActive,
      animateEntrance: widget.animateEntrance,
      title: l10n.auth_createUser_step1_title,
      footer: widget.footer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            maxLength: widget.maxLength,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            cursorColor: colorScheme.primary,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: l10n.auth_createUser_nameHint,
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 24,
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
              errorText: errorText,
              errorStyle: TextStyle(
                color: colorScheme.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
              isDense: true,
              border: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: colorScheme.primary,
                  width: 2.0,
                ),
              ),
              errorBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: colorScheme.error,
                  width: 2.0,
                ),
              ),
              focusedErrorBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: colorScheme.error,
                  width: 2.0,
                ),
              ),
            ),
            onTap: () {
              if (!_touched) setState(() => _touched = true);
            },
            onChanged: (value) {
              widget.onNameChanged(value);
              if (_touched) setState(() {});
            },
            onFieldSubmitted: (_) {
              setState(() => _touched = true);
            },
          ),
        ],
      ),
    );
  }
}
