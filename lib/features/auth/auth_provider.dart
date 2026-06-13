import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cluemap/features/account/user/profile.dart';
import 'package:cluemap/features/auth/profile_cache.dart';

enum AuthStatus {
  unknown, // 起動直後
  unauthenticated, // 未ログイン
  authenticated, // ログイン済み
}

/// Thrown when `get-profile` still shows onboarding incomplete after finalize.
class ProfileRefreshAfterFinalizeException implements Exception {
  ProfileRefreshAfterFinalizeException();
}

final authStatusProvider = StreamProvider<AuthStatus>((ref) async* {
  yield AuthStatus.unknown;

  final session = Supabase.instance.client.auth.currentSession;
  yield session == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;

  await for (final state in Supabase.instance.client.auth.onAuthStateChange) {
    yield state.session == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;
  }
});

/// 認証済みユーザーの Profile。キャッシュ優先で表示し、get-profile で更新する。
final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, Profile?>(ProfileNotifier.new);

class ProfileNotifier extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    final status = ref.watch(authStatusProvider).valueOrNull;

    if (status == null || status == AuthStatus.unknown) return null;
    if (status == AuthStatus.unauthenticated) {
      await clearProfileCache();
      return null;
    }

    Profile? cached;
    try {
      cached = await getProfileCache();
      if (cached != null) state = AsyncValue.data(cached);
    } catch (_) {
      // Keep going with network fetch only.
    }

    try {
      final profile = await _getProfileWithInitRetryIfNotFound();
      if (profile != null) {
        await setProfileCache(profile);
        return profile;
      }
      return cached;
    } catch (_) {
      return cached;
    }
  }

  /// `get-profile` がユーザ未作成で 404 になることがある（認証直後にここが
  /// `init-user-profile` より先に走るレース）。その場合だけ init して1回だけ再取得する。
  Future<Profile?> _getProfileWithInitRetryIfNotFound() async {
    Profile? parseOk(FunctionResponse response) {
      if (response.status != 200) return null;
      final raw = response.data;
      if (raw is! Map) return null;
      final data = Map<String, dynamic>.from(
        raw.map((k, v) => MapEntry(k.toString(), v)),
      );
      return Profile.fromJson(data);
    }

    try {
      final response = await _invokeFunctionWithRefresh('get-profile');
      final profile = parseOk(response);
      if (profile != null) return profile;

      if (response.status == 404) {
        await _invokeFunctionWithRefresh('init-user-profile');
        final retry = await _invokeFunctionWithRefresh('get-profile');
        return parseOk(retry);
      }
      return null;
    } on FunctionException catch (e) {
      if (e.status != 404) rethrow;
      await _invokeFunctionWithRefresh('init-user-profile');
      final retry = await _invokeFunctionWithRefresh('get-profile');
      return parseOk(retry);
    }
  }
}

/// 初回登録直後など `public.users` / `public.profiles` の行が未作成なケースを想定し、
/// `docs/task/02-auth.md` のフロー（SMS verify 完了後）で呼び出して初期化する。
///
/// RLS でクライアントからの INSERT が拒否され得るため、service_role の
/// `init-user-profile` Edge Function に委ねる（`birthdate` は NULL のまま）。
Future<void> ensureUserAndProfileInitializedAfterAuth() async {
  final client = Supabase.instance.client;
  if (client.auth.currentUser == null) return;

  final response = await _invokeFunctionWithRefresh('init-user-profile');
  if (response.status == 200) return;

  final data = response.data;
  final msg = data is Map && data['error'] != null
      ? data['error'].toString()
      : 'status ${response.status}';
  throw Exception(msg);
}

/// オンボーディング「完成」: `finalize-onboarding` Edge Function（service_role）で
/// `users.name` / `users.birthdate` / name 由来 `users.handle` を確定する。
///
/// [iconStoragePath]: クライアントが Storage に上げたオブジェクトパス（任意）。
Future<void> finalizeOnboardingAfterCreateUser({
  required String displayName,
  required DateTime birthdate,
  String? iconStoragePath,
}) async {
  final y = birthdate.year.toString().padLeft(4, '0');
  final m = birthdate.month.toString().padLeft(2, '0');
  final d = birthdate.day.toString().padLeft(2, '0');
  final birthStr = '$y-$m-$d';

  final body = <String, dynamic>{
    'name': displayName.trim(),
    'birthdate': birthStr,
    if (iconStoragePath != null && iconStoragePath.trim().isNotEmpty)
      'icon': iconStoragePath.trim(),
  };

  final response =
      await _invokeFunctionWithRefresh('finalize-onboarding', body: body);
  if (response.status == 200) {
    await clearProfileCache();
    return;
  }

  final data = response.data;
  final msg = data is Map && data['error'] != null
      ? data['error'].toString()
      : 'status ${response.status}';
  throw Exception(msg);
}

/// After a successful `finalize-onboarding`, reloads [profileProvider] so the
/// router sees a non-null [Profile.birthdate] and does not redirect back to
/// `/create-user` when navigating home.
///
/// [finalizeOnboardingAfterCreateUser] already clears the on-disk profile cache;
/// this invalidates the in-memory provider and waits for `get-profile` to
/// complete. One short retry covers brief replication / timing lag.
Future<void> refreshProfileAfterFinalize(WidgetRef ref) async {
  Future<Profile?> load() async {
    ref.invalidate(profileProvider);
    return ref.read(profileProvider.future);
  }

  Profile? profile;
  try {
    profile = await load();
  } catch (_) {
    profile = null;
  }

  if (profile?.birthdate != null) return;

  await Future<void>.delayed(const Duration(milliseconds: 450));

  try {
    profile = await load();
  } catch (_) {
    profile = null;
  }

  if (profile?.birthdate == null) {
    throw ProfileRefreshAfterFinalizeException();
  }
}

Future<FunctionResponse> _invokeFunctionWithRefresh(
  String name, {
  Map<String, dynamic>? body,
}) async {
  final client = Supabase.instance.client;
  try {
    return await client.functions.invoke(name, body: body);
  } on FunctionException catch (e) {
    // Edge Functions can reject an old access token with "Invalid JWT".
    // Refresh once and retry to make UX resilient to key rotation / stale sessions.
    if (e.status == 401) {
      try {
        await client.auth.refreshSession();
      } catch (_) {
        // If refresh fails, surface the original function error.
      }
      return await client.functions.invoke(name, body: body);
    }
    rethrow;
  }
}

/// サインアウトし、Profile キャッシュを削除する。遷移は呼び出し側で行う。
Future<void> signOutAndClearCache() async {
  await Supabase.instance.client.auth.signOut();
  await clearProfileCache();
}

/// delete-user Edge Function を実行。失敗時は例外を投げる。
Future<void> deleteUser() async {
  final response = await _invokeFunctionWithRefresh('delete-user');
  if (response.status != 200) {
    final msg = response.data is Map && response.data['error'] != null
        ? response.data['error'].toString()
        : 'status ${response.status}';
    throw Exception(msg);
  }
}
