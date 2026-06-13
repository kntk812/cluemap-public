import 'package:cluemap/features/account/user/public_user_summary_provider.dart';
import 'package:cluemap/features/account/component/profile_header/profile_header_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Avatar, name, and handle for the account profile page (below the [AppBar]).
///
/// Data from [publicUserSummaryProvider].
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.summaryAsync,
    required this.avatarBusy,
    this.onAvatarTap,
  });

  final AsyncValue<PublicUserSummary?> summaryAsync;
  final bool avatarBusy;
  final Future<void> Function()? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: summaryAsync.when(
        data: (summary) => ProfileHeaderBody(
          summary: summary,
          avatarBusy: avatarBusy,
          onAvatarTap: onAvatarTap,
        ),
        loading: () => SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          ),
        ),
        error: (_, __) => ProfileHeaderBody(
          summary: null,
          avatarBusy: avatarBusy,
          onAvatarTap: onAvatarTap,
        ),
      ),
    );
  }
}
