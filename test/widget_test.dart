import 'package:flutter_test/flutter_test.dart';
import 'package:cluemap/features/account/page_account_profile.dart';
import 'package:cluemap/features/main_navigation.dart';
import 'package:cluemap/shared/page_router.dart';

/// Compile-time and route wiring smoke checks (no full app bootstrap).
void main() {
  test('AppRoutes for profile, settings, DM', () {
    expect(AppRoutes.profile, '/profile/:userId');
    expect(AppRoutes.settings, '/settings');
    expect(AppRoutes.dm, '/dm');
    expect(AppRoutes.profileLocation('uid'), '/profile/uid');
    expect(
      AppRoutes.dmChatLocation('00000000-0000-0000-0000-000000000001'),
      '/dm/chat/00000000-0000-0000-0000-000000000001',
    );
  });

  test('MainNavigation and AccountProfilePage constructible', () {
    expect(const MainNavigation(), isA<MainNavigation>());
    expect(
      const AccountProfilePage(userId: 'x'),
      isA<AccountProfilePage>(),
    );
  });
}
