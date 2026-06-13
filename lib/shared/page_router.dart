import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cluemap/features/auth/page_welcome.dart';
import 'package:cluemap/features/auth/create_user/page_create_user.dart';
import 'package:cluemap/features/main_navigation.dart';
import 'package:cluemap/shared/image/page_camera.dart';
import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/account/user/profile.dart';
import 'package:cluemap/features/auth/page_phone_login.dart';
import 'package:cluemap/features/auth/page_verify_phone_number.dart';
import 'package:cluemap/features/post/page_create_post.dart';
import 'package:cluemap/features/account/page_account_profile.dart';
import 'package:cluemap/features/account/page_account_settings.dart';
import 'package:cluemap/features/dm/dm_list/page_dm_list.dart';
import 'package:cluemap/features/dm/page_chat.dart';
import 'package:cluemap/features/dm/page_dm_add_users.dart';
import 'package:cluemap/features/dm/page_chat_thread.dart';
import 'package:cluemap/features/notification/notification_manager.dart';

/// define all app routes
class AppRoutes {
  static const home = '/';
  static const camera = '/camera';
  static const welcome = '/welcome';
  static const phone = '/phone';
  static const verify = '/verify';
  static const createUser = '/create-user';
  static const createPost = '/create-post';
  static const settings = '/settings';
  static const dm = '/dm';

  /// New chat participant picker. Query `kind=dm` (single select) or `kind=group` (multi).
  static const dmNewUsers = '/dm/new/users';

  /// GoRoute path pattern `/dm/chat/:conversationId`. Use [dmChatLocation] to navigate.
  static const dmChat = '/dm/chat/:conversationId';
  static const dmChatThread = '/dm/chat/:conversationId/thread/:rootMessageId';

  /// GoRoute path pattern `/profile/:userId`. Use [profileLocation] to navigate.
  static const profile = '/profile/:userId';

  static String profileLocation(String userId) => '/profile/$userId';

  static String dmChatLocation(String conversationId) =>
      '/dm/chat/${Uri.encodeComponent(conversationId)}';

  static String dmChatThreadLocation(
          String conversationId, String rootMessageId) =>
      '/dm/chat/${Uri.encodeComponent(conversationId)}/thread/${Uri.encodeComponent(rootMessageId)}';

  static String dmNewUsersLocation({required String kind}) {
    final k = kind == 'group' ? 'group' : 'dm';
    return '$dmNewUsers?kind=$k';
  }

  static String dmFolderLocation({
    required String folderId,
    required String folderName,
  }) {
    final id = Uri.encodeQueryComponent(folderId);
    final name = Uri.encodeQueryComponent(folderName);
    return '$dm?folderId=$id&folderName=$name';
  }

  static const authFlowPaths = {welcome, phone, verify};
}

/// Single [GoRouter] instance: do **not** `ref.watch` auth/profile here, or each
/// profile load recreates the router and resets to [AppRoutes.home] (verify → home
/// flash → create-user).
final routerProvider = Provider<GoRouter>((ref) {
  final refreshTick = ValueNotifier(0);
  void scheduleRedirectRefresh() => refreshTick.value++;

  ref.listen<AsyncValue<AuthStatus>>(authStatusProvider, (previous, next) {
    final prevAuth = previous?.valueOrNull;
    final nextAuth = next.valueOrNull;

    if (nextAuth == AuthStatus.authenticated &&
        prevAuth != AuthStatus.authenticated) {
      ref.read(notificationManagerProvider).initialize();
    } else if (nextAuth == AuthStatus.unauthenticated &&
        prevAuth == AuthStatus.authenticated) {
      ref.read(notificationManagerProvider).removeToken();
    }

    scheduleRedirectRefresh();
  });
  ref.listen<AsyncValue<Profile?>>(profileProvider, (_, __) {
    scheduleRedirectRefresh();
  });
  ref.onDispose(refreshTick.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refreshTick,
    routes: _buildRoutes(),
    redirect: (context, state) => _redirect(
      context,
      state,
      ref.read(authStatusProvider).valueOrNull,
      ref.read(profileProvider),
    ),
    errorBuilder: (context, state) => _errorBuilder(ref, context, state),
    debugLogDiagnostics: false,
  );
});

List<RouteBase> _buildRoutes() {
  return [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const MainNavigation(),
    ),
    GoRoute(
      path: AppRoutes.camera,
      // Slide from right (modal-style).
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const PageCamera(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.ease;
            final tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => const WelcomePage(),
    ),
    GoRoute(
      path: AppRoutes.phone,
      builder: (context, state) => const PhonePage(),
    ),
    GoRoute(
      path: AppRoutes.verify,
      builder: (context, state) {
        final phoneNumber = state.extra as String;
        return VerifyPage(phoneNumber: phoneNumber);
      },
    ),
    GoRoute(
      path: AppRoutes.createPost,
      builder: (context, state) {
        final placeIds = state.extra as List<String>?;
        return PageCreatePost(placeIds: placeIds);
      },
    ),
    GoRoute(
      path: AppRoutes.createUser,
      builder: (context, state) => const PageCreateUser(),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) {
        final userId = state.pathParameters['userId']!;
        return AccountProfilePage(userId: userId);
      },
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const PageAccountSettings(),
    ),
    // List `/dm` after `/dm/chat/...` so specific paths resolve first.
    GoRoute(
      path: AppRoutes.dmChatThread,
      builder: (context, state) {
        final conversationId = state.pathParameters['conversationId']!;
        final rootMessageId = state.pathParameters['rootMessageId']!;
        return PageChatThread(
          conversationId: Uri.decodeComponent(conversationId),
          rootMessageId: Uri.decodeComponent(rootMessageId),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.dmChat,
      builder: (context, state) {
        final id = state.pathParameters['conversationId']!;
        return PageChat(conversationId: Uri.decodeComponent(id));
      },
    ),
    GoRoute(
      path: AppRoutes.dmNewUsers,
      builder: (context, state) => const PageDmAddUsers(),
    ),
    GoRoute(
      path: AppRoutes.dm,
      builder: (context, state) {
        final folderId = state.uri.queryParameters['folderId'];
        final folderName = state.uri.queryParameters['folderName'];
        return DmListPage(folderId: folderId, folderName: folderName);
      },
    ),
  ];
}

/// Returns redirect target path, or null to stay. [status] is from [authStatusProvider].
String? _redirect(
  BuildContext context,
  GoRouterState state,
  AuthStatus? status,
  AsyncValue<Profile?> profileAsync,
) {
  final path = state.uri.path;
  final inAuthFlow = AppRoutes.authFlowPaths.contains(path);

  // Still loading or resolving; don't redirect yet.
  if (status == null || status == AuthStatus.unknown) {
    return null;
  }

  if (status == AuthStatus.unauthenticated) {
    if (inAuthFlow) return null;
    if (path == AppRoutes.settings || path.startsWith('/dm')) {
      return AppRoutes.welcome;
    }
    if (path.startsWith('/profile/') && path.length > '/profile/'.length) {
      return AppRoutes.welcome;
    }
    return AppRoutes.welcome;
  }

  // Signed in: gate users who have not finished onboarding (birthdate unset).
  //
  // Important: `profileProvider` resolves async; while loading (or if it hasn't
  // produced a value yet), don't redirect to avoid loops/flicker.
  if (status == AuthStatus.authenticated) {
    // Welcome / phone / verify: resolve profile first, then go straight to the
    // real destination (skip home → create-user double hop and map flash).
    if (inAuthFlow) {
      if (profileAsync.isLoading) return null;
      final profile = profileAsync.valueOrNull;
      if (profile == null) return null;
      if (profile.birthdate == null) return AppRoutes.createUser;
      return AppRoutes.home;
    }

    if (profileAsync.isLoading) return null;
    final profile = profileAsync.valueOrNull;
    if (profile == null) return null;

    final needsOnboarding = profile.birthdate == null;

    if (needsOnboarding) {
      if (path == AppRoutes.createUser) return null;
      return AppRoutes.createUser;
    }

    // Completed onboarding: don't allow lingering on create-user.
    if (path == AppRoutes.createUser) return AppRoutes.home;
  }
  return null;
}

/// Unknown/404 route. Redirect in next frame (context not usable for navigation here).
Widget _errorBuilder(Ref ref, BuildContext context, GoRouterState state) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) {
      final status = ref.read(authStatusProvider).valueOrNull;
      if (status == AuthStatus.unauthenticated) {
        context.go(AppRoutes.welcome);
      } else {
        context.go(AppRoutes.home);
      }
    }
  });
  return const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );
}
