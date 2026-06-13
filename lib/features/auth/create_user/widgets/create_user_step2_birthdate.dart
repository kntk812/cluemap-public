import 'package:cluemap/features/auth/create_user/widgets/widget_create_step.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const _kBirthdatePlaceholderYear = 'YYYY';
const _kBirthdatePlaceholderMonth = 'MM';
const _kBirthdatePlaceholderDay = 'DD';

class CreateUserStep2Birthdate extends StatefulWidget {
  const CreateUserStep2Birthdate({
    super.key,
    required this.isActive,
    required this.animateEntrance,
    required this.birthdate,
    required this.validate,
    required this.onBirthdateChanged,
    required this.errorRevealCount,
    this.footer,
  });

  final Widget? footer;

  final bool isActive;
  final bool animateEntrance;
  final DateTime? birthdate;
  final String? Function(DateTime? value) validate;
  final ValueChanged<DateTime?> onBirthdateChanged;

  /// Incremented by parent when user taps Next while invalid — shows errors.
  final int errorRevealCount;

  @override
  State<CreateUserStep2Birthdate> createState() =>
      _CreateUserStep2BirthdateState();
}

class _CreateUserStep2BirthdateState extends State<CreateUserStep2Birthdate> {
  bool _touched = false;

  @override
  void didUpdateWidget(covariant CreateUserStep2Birthdate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorRevealCount != oldWidget.errorRevealCount) {
      setState(() => _touched = true);
    }
  }

  Future<void> _pickBirthdate() async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final lastDate = DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(1900, 1, 1);

    DateTime initial = widget.birthdate ??
        DateTime(
          now.year - 18,
          now.month,
          now.day,
        );
    if (initial.isAfter(lastDate)) initial = lastDate;
    if (initial.isBefore(firstDate)) initial = firstDate;

    var selected = initial;

    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text(
                        l10n.auth_createUser_birthdatePickerCancel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(selected),
                      child: Text(
                        l10n.auth_createUser_birthdatePickerDone,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 216,
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    brightness: theme.brightness,
                    primaryColor: theme.colorScheme.primary,
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: initial,
                    minimumDate: firstDate,
                    maximumDate: lastDate,
                    onDateTimeChanged: (DateTime value) {
                      selected = value;
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;
    setState(() => _touched = true);
    if (picked != null) {
      widget.onBirthdateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final errorText = _touched ? widget.validate(widget.birthdate) : null;
    final hasDate = widget.birthdate != null;
    final lineColor = errorText != null ? cs.error : cs.primary;

    final segmentStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 36,
      fontWeight: FontWeight.w500,
    );

    return CreateStepWidget(
      isActive: widget.isActive,
      animateEntrance: widget.animateEntrance,
      title: l10n.auth_createUser_step2_title,
      footer: widget.footer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: l10n.auth_createUser_birthdateSelect,
            hint: l10n.auth_createUser_birthdateHint,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _pickBirthdate,
                splashFactory: theme.splashFactory,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DateSegment(
                          text: hasDate
                              ? '${widget.birthdate!.year}'
                              : _kBirthdatePlaceholderYear,
                          isPlaceholder: !hasDate,
                          lineColor: lineColor,
                          textStyle: segmentStyle,
                          colorScheme: cs,
                        ),
                        const SizedBox(width: 16),
                        _DateSegment(
                          text: hasDate
                              ? widget.birthdate!.month
                                  .toString()
                                  .padLeft(2, '0')
                              : _kBirthdatePlaceholderMonth,
                          isPlaceholder: !hasDate,
                          lineColor: lineColor,
                          textStyle: segmentStyle,
                          colorScheme: cs,
                        ),
                        const SizedBox(width: 16),
                        _DateSegment(
                          text: hasDate
                              ? widget.birthdate!.day.toString().padLeft(2, '0')
                              : _kBirthdatePlaceholderDay,
                          isPlaceholder: !hasDate,
                          lineColor: lineColor,
                          textStyle: segmentStyle,
                          colorScheme: cs,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (errorText != null)
            Text(
              errorText,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.error,
              ),
            )
          else
            Text(
              l10n.auth_createUser_birthdateLockedNotice,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _DateSegment extends StatelessWidget {
  const _DateSegment({
    required this.text,
    required this.isPlaceholder,
    required this.lineColor,
    required this.textStyle,
    required this.colorScheme,
  });

  final String text;
  final bool isPlaceholder;
  final Color lineColor;
  final TextStyle? textStyle;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: textStyle?.copyWith(
              color: isPlaceholder
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.onSurface,
            ),
          ),
          Container(
            height: 2,
            color: lineColor,
          ),
        ],
      ),
    );
  }
}
