import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/account/user/public_profile_provider.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Profile tab: fetches `profiles` only when this widget is built (tab visible).
///
/// [AutomaticKeepAliveClientMixin] keeps the tab so a second visit does not refetch
/// unless the provider is invalidated.
class AccountProfileTab extends ConsumerStatefulWidget {
  const AccountProfileTab({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<AccountProfileTab> createState() => _AccountProfileTabState();
}

class _AccountProfileTabState extends ConsumerState<AccountProfileTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profileAsync = ref.watch(publicProfileProvider(widget.userId));

    return profileAsync.when(
      data: (row) => _ProfileBody(
        row: row,
        l10n: l10n,
        theme: theme,
        colorScheme: colorScheme,
      ),
      loading: () => Center(
        child: CircularProgressIndicator(color: colorScheme.primary),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.account_profile_loadError,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.row,
    required this.l10n,
    required this.theme,
    required this.colorScheme,
  });

  static const int _maxCards = 50;
  static const int _maxItemsPerCard = 30;

  final PublicProfileRow row;
  final AppLocalizations l10n;
  final ThemeData theme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final cards = _buildProfileDataCards(row.profileData);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatBlock(
                      label: l10n.account_profile_statPosts,
                      value: row.postsCount,
                      theme: theme,
                      colorScheme: colorScheme,
                    ),
                    _StatBlock(
                      label: l10n.account_profile_statMeets,
                      value: row.meetsCount,
                      theme: theme,
                      colorScheme: colorScheme,
                    ),
                    _StatBlock(
                      label: l10n.account_profile_statFollowers,
                      value: row.followersCount,
                      theme: theme,
                      colorScheme: colorScheme,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (cards.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.account_profile_dataEmpty,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: cards[index],
                ),
                childCount: cards.length,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildProfileDataCards(Map<String, dynamic> raw) {
    final out = <Widget>[];
    var cardCount = 0;
    for (final entry in raw.entries) {
      if (cardCount >= _maxCards) {
        debugPrint(
          'account profile_data: truncated cards at $_maxCards (plan limit)',
        );
        break;
      }
      final cardKey = entry.key;
      final cardValue = entry.value;
      if (cardValue is! Map) {
        debugPrint(
          'account profile_data: skip non-map card "$cardKey" '
          '(${cardValue.runtimeType})',
        );
        continue;
      }
      Map<String, dynamic> items;
      try {
        items = Map<String, dynamic>.from(
          cardValue.map((k, v) => MapEntry(k.toString(), v)),
        );
      } catch (e, st) {
        debugPrint(
          'account profile_data: skip card "$cardKey" coerce failed: $e\n$st',
        );
        continue;
      }
      if (items.isEmpty) continue;

      final tiles = <Widget>[];
      var itemCount = 0;
      for (final itemEntry in items.entries) {
        if (itemCount >= _maxItemsPerCard) {
          debugPrint(
            'account profile_data: card "$cardKey" truncated items at '
            '$_maxItemsPerCard',
          );
          break;
        }
        final label = itemEntry.key;
        final text = _displayItemValue(itemEntry.value, cardKey, label);
        itemCount++;
        if (text == null) continue;
        tiles.add(
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              label,
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }

      if (tiles.isEmpty) {
        cardCount++;
        continue;
      }

      out.add(
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  cardKey,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...tiles,
              ],
            ),
          ),
        ),
      );
      cardCount++;
    }
    return out;
  }
}

String? _displayItemValue(
  dynamic item,
  String cardKey,
  String itemKey,
) {
  try {
    if (item is Map) {
      final m = Map<String, dynamic>.from(
        item.map((k, v) => MapEntry(k.toString(), v)),
      );
      if (m.containsKey('val')) {
        return _formatProfileVal(m['val']);
      }
      return _formatLooseMap(m);
    }
    return _formatProfileVal(item);
  } catch (e, st) {
    debugPrint(
      'account profile_data: skip item "$cardKey" / "$itemKey": $e\n$st',
    );
    return null;
  }
}

String? _formatProfileVal(dynamic v) {
  if (v == null) return null;
  if (v is String) {
    final t = v.trim();
    return t.isEmpty ? null : t;
  }
  if (v is num || v is bool) return v.toString();
  if (v is List) {
    final parts = <String>[];
    for (final e in v) {
      final s = _formatProfileVal(e);
      if (s != null) parts.add(s);
    }
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }
  if (v is Map) {
    try {
      final encoded = const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(
          v.map((k, val) => MapEntry(k.toString(), val)),
        ),
      );
      return encoded;
    } catch (e) {
      debugPrint('account profile_data: val map encode failed: $e');
      return v.toString();
    }
  }
  return v.toString();
}

String? _formatLooseMap(Map<String, dynamic> m) {
  if (m.isEmpty) return null;
  final buf = StringBuffer();
  for (final e in m.entries) {
    final line = _formatProfileVal(e.value);
    if (line == null) continue;
    buf.writeln('${e.key}: $line');
  }
  final s = buf.toString().trim();
  return s.isEmpty ? null : s;
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.theme,
    required this.colorScheme,
  });

  final String label;
  final int value;
  final ThemeData theme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value.toString(),
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
