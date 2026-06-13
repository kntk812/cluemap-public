import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/l10n_provider.dart';
import 'package:cluemap/shared/page_router.dart';

/// Account settings: language, legal links, sign-out, delete account.
class PageAccountSettings extends ConsumerWidget {
  const PageAccountSettings({super.key});

  static const _localeEn = Locale('en', 'US');
  static const _localeJa = Locale('ja', 'JP');

  Future<void> _signOutAndGoToWelcome(BuildContext context) async {
    await signOutAndClearCache();
    if (context.mounted) {
      context.go(AppRoutes.welcome);
    }
  }

  String _languageSubtitle(Locale locale, AppLocalizations l10n) {
    if (locale.languageCode == 'ja') {
      return l10n.account_settings_languageJapanese;
    }
    return l10n.account_settings_languageEnglish;
  }

  Locale _coerceSupportedLocale(Locale locale) =>
      locale.languageCode == 'ja' ? _localeJa : _localeEn;

  Future<void> _launchUrl(
    BuildContext context,
    String url,
    String failureMessage,
  ) async {
    final uri = Uri.parse(url);
    final launched =
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
    }
  }

  /// Web の言語パス（`ja` 以外は英語ページへ）
  String _legalSiteLocalePath(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return code == 'ja' ? 'ja' : 'en';
  }

  Future<void> _openTermsOfService(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await _launchUrl(
      context,
      'https://www.cluemap.net/${_legalSiteLocalePath(context)}/terms',
      l10n.auth_errorTerms,
    );
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await _launchUrl(
      context,
      'https://www.cluemap.net/${_legalSiteLocalePath(context)}/privacy-policy',
      l10n.auth_errorPrivacy,
    );
  }

  Future<void> _openCommunityGuidelines(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await _launchUrl(
      context,
      'https://www.cluemap.net/${_legalSiteLocalePath(context)}/community-guidelines',
      l10n.auth_errorCommunityGuidelines,
    );
  }

  Future<void> _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final current = ref.read(localeProvider);
    final group = _coerceSupportedLocale(current);
    final picked = await showDialog<Locale>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Text(l10n.account_settings_language),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.account_settings_languageEnglish),
                trailing: group == _localeEn
                    ? Icon(Symbols.check_rounded, color: theme.colorScheme.primary)
                    : null,
                onTap: () => Navigator.of(context).pop(_localeEn),
              ),
              ListTile(
                title: Text(l10n.account_settings_languageJapanese),
                trailing: group == _localeJa
                    ? Icon(Symbols.check_rounded, color: theme.colorScheme.primary)
                    : null,
                onTap: () => Navigator.of(context).pop(_localeJa),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.account_cancel),
            ),
          ],
        );
      },
    );
    if (picked != null) {
      ref.read(localeProvider.notifier).state = picked;
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.account_delete),
          content: Text(l10n.account_deleteConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.account_cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                l10n.account_confirmDelete,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        );
      },
    );
    if (shouldDelete != true || !context.mounted) return;

    try {
      await deleteUser();
      if (!context.mounted) return;
      await _signOutAndGoToWelcome(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.account_errorDelete(e.toString())),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = ref.watch(localeProvider);
    final displayLocale = _coerceSupportedLocale(locale);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.account_settings_title),
      ),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.account_settings_language),
            subtitle: Text(
              _languageSubtitle(displayLocale, l10n),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            onTap: () => _showLanguagePicker(context, ref, l10n),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.account_settings_sectionLegal,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
          ListTile(
            title: Text(l10n.auth_termsLink),
            trailing: Icon(
              Symbols.open_in_new_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () => _openTermsOfService(context),
          ),
          ListTile(
            title: Text(l10n.auth_privacyLink),
            trailing: Icon(
              Symbols.open_in_new_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () => _openPrivacyPolicy(context),
          ),
          ListTile(
            title: Text(l10n.auth_communityGuidelinesLink),
            trailing: Icon(
              Symbols.open_in_new_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () => _openCommunityGuidelines(context),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.account_settings_sectionAccount,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
          ListTile(
            title: Text(
              l10n.account_logout,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationColor: colorScheme.primary,
              ),
            ),
            onTap: () => _signOutAndGoToWelcome(context),
          ),
          ListTile(
            title: Text(
              l10n.account_delete,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.error,
                decoration: TextDecoration.underline,
                decorationColor: colorScheme.error,
              ),
            ),
            onTap: () => _confirmDeleteAccount(context),
          ),
        ],
      ),
    );
  }
}
