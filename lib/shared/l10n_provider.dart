import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// 言語（Locale）を管理するプロバイダー
/// 初期値は日本語（ja, JP）に設定
/// English: const Locale('en', 'US')
/// Chinese(zh-CN): const Locale('zh', 'CN')
/// Chinese(zh-TW): const Locale('zh', 'TW')
/// Chinese(zh-HK): const Locale('zh', 'HK')
/// Korean: const Locale('ko', 'KR')
/// French: const Locale('fr', 'FR')
/// German: const Locale('de', 'DE')
/// Portuguese: const Locale('pt', 'PT')
/// Russian: const Locale('ru', 'RU')
/// Indonesian: const Locale('id', 'ID')
/// Spanish: const Locale('es', 'ES')
/// Japanese: const Locale('ja', 'JP')
final localeProvider = StateProvider<Locale>((ref) {
  return const Locale('ja', 'JP');
});

/// contextなしで AppLocalizations にアクセスするためのプロバイダー（オプション）
/// 基本的には context から AppLocalizations.of(context) を使うのが標準的ですが、
/// ロジック内で使いたい場合などに便利です。
final l10nProvider = Provider<AppLocalizations>((ref) {
  final locale = ref.watch(localeProvider);
  return lookupAppLocalizations(locale);
});
