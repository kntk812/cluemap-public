import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pushTokenRepositoryProvider = Provider<PushTokenRepository>((ref) {
  return PushTokenRepository(Supabase.instance.client);
});

class PushTokenRepository {
  const PushTokenRepository(this._client);

  final SupabaseClient _client;

  /// UPSERT push token to public.user_push_tokens
  Future<void> upsertToken(String token, String platform, String? deviceId) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await _client.from('user_push_tokens').upsert(
      {
        'user_id': user.id,
        'token': token,
        'platform': platform,
        'device_id': deviceId,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'user_id, token',
    );
  }

  /// Remove token when logging out
  Future<void> removeToken(String token) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await _client.from('user_push_tokens').delete().match({
      'user_id': user.id,
      'token': token,
    });
  }
}
