import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cluemap/features/account/user/profile.dart';

/// キャッシュキー（キー衝突防止用）
abstract class CacheKeys {
  static const profile = 'profile_cache';
}

/// デバイスに保存された Profile を読み込む。なければ null。
Future<Profile?> getProfileCache() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonStr = prefs.getString(CacheKeys.profile);
  if (jsonStr == null) return null;
  try {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return Profile.fromJson(map);
  } catch (_) {
    return null;
  }
}

/// Profile をデバイスに保存する。
Future<void> setProfileCache(Profile profile) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(CacheKeys.profile, jsonEncode(profile.toJson()));
}

/// デバイスに保存された Profile を削除する（ログアウト・アカウント削除時など）。
Future<void> clearProfileCache() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(CacheKeys.profile);
}
