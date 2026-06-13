import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/account/account_posts_tab.dart';
import 'package:cluemap/features/account/account_profile_tab.dart';
import 'package:cluemap/features/account/component/profile_header/account_profile_avatar_edit.dart';
import 'package:cluemap/features/account/component/profile_header/profile_header.dart';
import 'package:cluemap/features/account/user/public_user_summary_provider.dart';
import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/page_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Profile shell for any user ([userId]): AppBar, header, Posts / Profile tabs.
class AccountProfilePage extends ConsumerStatefulWidget {
  const AccountProfilePage({
    super.key,
    required this.userId,
  });

  final String userId;

  @override
  ConsumerState<AccountProfilePage> createState() => _AccountProfilePageState();
}

class _AccountProfilePageState extends ConsumerState<AccountProfilePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  var _profileTabActivated = false;
  var _avatarBusy = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_syncProfileTabActivation);
  }

  void _syncProfileTabActivation() {
    if (!mounted) return;
    if (_tabController.index == 1 && !_profileTabActivated) {
      setState(() => _profileTabActivated = true);
    }
  }

  Future<void> _onEditAvatarTap() => runAccountProfileAvatarEditFlow(
        context: context,
        ref: ref,
        userId: widget.userId,
        setAvatarBusy: (busy) {
          if (mounted) setState(() => _avatarBusy = busy);
        },
      );

  @override
  void dispose() {
    _tabController.removeListener(_syncProfileTabActivation);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summaryAsync = ref.watch(publicUserSummaryProvider(widget.userId));
    final currentUserId = ref.watch(profileProvider).valueOrNull?.id ??
        Supabase.instance.client.auth.currentUser?.id;
    final isOwnProfile =
        currentUserId != null && currentUserId == widget.userId;

    final String appBarTitle = summaryAsync.when(
      data: (summary) {
        final h = summary?.handle ?? '';
        return h.isNotEmpty ? '@$h' : l10n.account_title;
      },
      loading: () => l10n.account_loading,
      error: (_, __) => l10n.account_title,
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 16,
        title: Text(appBarTitle),
        actionsPadding: const EdgeInsets.only(right: 12.0),
        actions: [
          if (!isOwnProfile)
            IconButton(
              tooltip: l10n.nav_mail,
              icon: const Icon(
                Symbols.mail_rounded,
              ),
              onPressed: () => context.push(AppRoutes.dm),
            ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(
              Symbols.menu_rounded,
            ),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeader(
            summaryAsync: summaryAsync,
            avatarBusy: _avatarBusy,
            onAvatarTap: isOwnProfile ? _onEditAvatarTap : null,
          ),
          TabBar(
            controller: _tabController,
            onTap: (index) {
              if (index == 1 && !_profileTabActivated) {
                setState(() => _profileTabActivated = true);
              }
            },
            tabs: [
              Tab(text: l10n.account_profile_tabPosts),
              Tab(text: l10n.account_profile_tabProfile),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                AccountPostsTab(
                  userId: widget.userId,
                  isOwnProfile: isOwnProfile,
                ),
                _profileTabActivated
                    ? AccountProfileTab(userId: widget.userId)
                    : const _InactiveProfileTabBody(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lightweight placeholder until the user opens the Profile tab (avoids eager fetch).
class _InactiveProfileTabBody extends StatelessWidget {
  const _InactiveProfileTabBody();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand();
  }
}
