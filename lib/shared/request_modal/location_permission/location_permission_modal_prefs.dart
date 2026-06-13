import 'package:shared_preferences/shared_preferences.dart';

/// 「次回から表示しない」用の単一フラグ（起動時・ルート共通）。
class LocationPermissionModalPrefs {
  LocationPermissionModalPrefs._();

  static const _keySkipModal = 'location_permission_modal_skip';

  static Future<bool> shouldSkip() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_keySkipModal) ?? false;
  }

  static Future<void> setSkip(bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_keySkipModal, value);
  }
}
