import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationManagerProvider = Provider<NotificationManager>((ref) {
  return NotificationManager();
});

/// プッシュ通知の端末トークン登録（Firebase / FCM）は使わない。
/// 通知は Supabase（Realtime / Edge Functions 等）側の設計に合わせて後から拡張する。
///
/// 端末トークンを DB に載せる場合は [PushTokenRepository] を利用する。
class NotificationManager {
  /// ログイン時に呼ぶ。現状は no-op。
  Future<void> initialize() async {}

  /// ログアウト時に呼ぶ。現状は no-op。
  Future<void> removeToken() async {}
}
