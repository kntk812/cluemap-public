import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import 'package:cluemap/shared/page_router.dart';
import 'package:cluemap/features/auth/sheet_country_picker/sheet_country_picker.dart';
import 'package:cluemap/features/auth/sheet_country_picker/country_codes.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class PhonePage extends ConsumerStatefulWidget {
  const PhonePage({super.key});

  @override
  ConsumerState<PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends ConsumerState<PhonePage> {
  final _phoneController = TextEditingController();
  final _focusNode = FocusNode();
  String? _errorMessage;
  CountryCode _selectedCountry = countryCodes.firstWhere((c) => c.code == 'JP');

  @override
  void initState() {
    super.initState();
    // 画面遷移後にキーボードを表示
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _validateAndSubmit() async {
    final l10n = AppLocalizations.of(context)!;
    final enteredText = _phoneController.text.trim();
    final phone = enteredText.replaceAll(RegExp(r'[^0-9]'), '');

    if (phone.isEmpty) {
      setState(() {
        _errorMessage = l10n.auth_errorInvalidPhoneNumber;
      });
      return;
    }

    if (phone.length < 9 || phone.length > 15) {
      setState(() {
        _errorMessage = l10n.auth_errorPhoneNumberLength;
      });
      return;
    }

    // 同じ数字の繰り返しを拒否
    if (RegExp(r'^(\d)\1+$').hasMatch(phone)) {
      setState(() {
        _errorMessage = l10n.auth_errorCorrectPhoneNumber;
      });
      return;
    }

    final phoneNumber = '${_selectedCountry.dialCode}$phone';

    try {
      await Supabase.instance.client.auth.signInWithOtp(phone: phoneNumber);
    } catch (e) {
      setState(() {
        _errorMessage = l10n.auth_errorSending;
      });
      return;
    }
    if (mounted) {
      context.push(AppRoutes.verify, extra: phoneNumber);
    }
  }

  void _showCountryPicker() {
    showCountryPicker(
      context,
      initial: _selectedCountry,
      onSelected: (country) => setState(() => _selectedCountry = country),
    );
  }

  Future<void> _launchUrl(String url, String failureMessage) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
    }
  }

  /// Web の言語パス（`ja` 以外は英語ページへ）
  String _legalSiteLocalePath() {
    final code = Localizations.localeOf(context).languageCode;
    return code == 'ja' ? 'ja' : 'en';
  }

  Future<void> _openTermsOfService() async {
    final l10n = AppLocalizations.of(context)!;
    await _launchUrl(
      'https://www.cluemap.net/${_legalSiteLocalePath()}/terms',
      l10n.auth_errorTerms,
    );
  }

  Future<void> _openPrivacyPolicy() async {
    final l10n = AppLocalizations.of(context)!;
    await _launchUrl(
      'https://www.cluemap.net/${_legalSiteLocalePath()}/privacy-policy',
      l10n.auth_errorPrivacy,
    );
  }

  Future<void> _openCommunityGuidelines() async {
    final l10n = AppLocalizations.of(context)!;
    await _launchUrl(
      'https://www.cluemap.net/${_legalSiteLocalePath()}/community-guidelines',
      l10n.auth_errorCommunityGuidelines,
    );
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
                l10n.auth_pleaseAuthenticate,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              GestureDetector(
                onTap: _showCountryPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Text(
                        '${_selectedCountry.flagEmoji} ${_selectedCountry.dialCode}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Symbols.arrow_drop_down_rounded,
                        weight: 500,
                        opticalSize: 24,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ],
                  ),
                ),
              ),
              TextField(
                controller: _phoneController,
                focusNode: _focusNode,
                keyboardType: TextInputType.phone,
                style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                decoration: InputDecoration(
                  hintText: l10n.auth_phoneNumber,
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 32,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0.15,
                        fontWeight: FontWeight.w500,
                      ),
                  errorText: _errorMessage,
                  errorStyle: TextStyle(
                    color: colorScheme.error,
                    fontSize: 12.5,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
                  isDense: true,
                  focusedBorder: UnderlineInputBorder(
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
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (value) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
                onSubmitted: (_) => _validateAndSubmit(),
              ),
              const SizedBox(height: 56),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14.0,
                  ),
                  children: [
                    TextSpan(text: l10n.auth_termsPrefix),
                    TextSpan(
                      text: l10n.auth_termsLink,
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          _openTermsOfService();
                        },
                    ),
                    TextSpan(text: l10n.common_separator),
                    TextSpan(
                      text: l10n.auth_privacyLink,
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          _openPrivacyPolicy();
                        },
                    ),
                    TextSpan(text: l10n.auth_termsListFinalSeparator),
                    TextSpan(
                      text: l10n.auth_communityGuidelinesLink,
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          _openCommunityGuidelines();
                        },
                    ),
                    TextSpan(text: l10n.auth_termsSuffix),
                  ],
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
                    onPressed: _validateAndSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      l10n.auth_sendCode,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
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
