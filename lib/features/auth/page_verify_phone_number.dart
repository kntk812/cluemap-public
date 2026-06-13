import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/features/auth/auth_provider.dart';

class VerifyPage extends ConsumerStatefulWidget {
  const VerifyPage({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends ConsumerState<VerifyPage> {
  final _codeController = TextEditingController();
  final _focusNode = FocusNode();
  String? _errorMessage;
  static const _codeLength = 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _validateAndSubmit() async {
    final l10n = AppLocalizations.of(context)!;
    final enteredText = _codeController.text.trim();
    final code = enteredText.replaceAll(RegExp(r'[^0-9]'), '');

    if (code.isEmpty || code.length != _codeLength) {
      setState(() {
        _errorMessage = l10n.auth_errorInvalidCode;
      });
      return;
    }

    try {
      await Supabase.instance.client.auth.verifyOTP(
        token: code,
        type: OtpType.sms,
        phone: widget.phoneNumber,
      );
    } catch (e) {
      setState(() {
        _errorMessage = l10n.auth_errorSending;
      });
      return;
    }

    // After SMS verify, ensure `public.users` / `public.profiles` exist via Edge Function
    // (service_role) so `get-profile` does not 404.
    try {
      await ensureUserAndProfileInitializedAfterAuth();
    } catch (_) {
      // Keep UX simple: show a generic error and allow retry.
      if (mounted) {
        setState(() {
          _errorMessage = l10n.auth_errorSending;
        });
      }
      return;
    }

    if (mounted) {
      // Let GoRouter redirect: same router instance + inAuthFlow → /create-user
      // when birthdate is unset (no home flash from router recreation).
      ref.invalidate(profileProvider);
      try {
        await ref.read(profileProvider.future);
      } catch (_) {}
    }
  }

  Future<void> _resendCode() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _errorMessage = null;
    });

    try {
      await Supabase.instance.client.auth.signInWithOtp(
        phone: widget.phoneNumber,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.auth_resendSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = l10n.auth_resendError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: IconButton(
            icon: Icon(
              Symbols.arrow_back_ios_new_rounded,
              weight: 400,
              opticalSize: 24,
              color: colorScheme.onSurface,
            ),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              Text(
                l10n.auth_enterCode,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.auth_enterCodeDesc,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: gray,
                ),
              ),
              const SizedBox(height: 48),

              // Custom Code Input
              Stack(
                alignment: Alignment.center,
                children: [
                  // Hidden TextField for input handling
                  Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: _codeController,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.number,
                      maxLength: _codeLength,
                      // 自動入力
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (value) {
                        setState(() {
                          _errorMessage = null;
                        });
                        if (value.length == _codeLength) {
                          _validateAndSubmit();
                        }
                      },
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  // Visible Boxes
                  GestureDetector(
                    onTap: () => _focusNode.requestFocus(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_codeLength, (index) {
                        final text = _codeController.text;
                        final char = index < text.length ? text[index] : '';
                        final isFocused =
                            index == text.length && _focusNode.hasFocus;
                        final isFilled = index < text.length;

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 48,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isFocused
                                ? colorScheme.primary.op08
                                : const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isFocused
                                  ? colorScheme.primary
                                  : (isFilled
                                      ? black.op10
                                      : Colors.transparent),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            char.isNotEmpty ? '●' : '',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isFocused ? colorScheme.primary : black,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: colorScheme.error.op10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),

              TextButton(
                onPressed: _resendCode,
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  l10n.auth_resendButton,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const Spacer(),

              Padding(
                padding:
                    EdgeInsets.only(bottom: bottomPadding > 0 ? 16.0 : 48.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 51,
                  child: ElevatedButton(
                    onPressed: _codeController.text.length == _codeLength
                        ? _validateAndSubmit
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      disabledBackgroundColor:
                          colorScheme.onSurface.withValues(alpha: 0.12),
                      disabledForegroundColor:
                          colorScheme.onSurface.withValues(alpha: 0.38),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      l10n.auth_next,
                      style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFFFFFFF),
                    ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
