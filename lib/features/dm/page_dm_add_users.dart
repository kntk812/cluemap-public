import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/features/dm/chat_list_provider.dart';
import 'package:cluemap/shared/image/supabase_signed_url_repository.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/page_router.dart';

/// Pick users for a new DM (`kind=dm`) or group (`kind=group`); then `go` to the new chat.
class PageDmAddUsers extends ConsumerStatefulWidget {
  const PageDmAddUsers({super.key});

  @override
  ConsumerState<PageDmAddUsers> createState() => _PageDmAddUsersState();
}

class _PageDmAddUsersState extends ConsumerState<PageDmAddUsers> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<ChatUserPickerRow> _users = const [];
  bool _loading = true;
  String? _loadError;
  String _searchQuery = '';

  String? _selectedDmUserId;
  final Set<String> _selectedGroupIds = {};

  bool _submitting = false;

  String get _kind {
    final raw =
        GoRouterState.of(context).uri.queryParameters['kind']?.toLowerCase() ??
            'dm';
    return raw == 'group' ? 'group' : 'dm';
  }

  bool get _isGroup => _kind == 'group';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    unawaited(_loadUsers());
  }

  void _onSearchChanged() {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final next = _searchController.text.trim();
      if (next == _searchQuery) return;
      setState(() => _searchQuery = next);
      unawaited(_loadUsers());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) {
      setState(() {
        _loading = false;
        _loadError = 'auth';
        _users = const [];
      });
      return;
    }
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final repo = ChatConversationsRepository(Supabase.instance.client);
      final list = await repo.listUsersForPicker(
        excludeUserId: uid,
        query: _searchQuery.isEmpty ? null : _searchQuery,
      );
      if (!mounted) return;
      setState(() {
        _users = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'load';
        _users = const [];
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (_isGroup) {
      if (_selectedGroupIds.isEmpty) return;
    } else {
      if (_selectedDmUserId == null) return;
    }

    setState(() => _submitting = true);
    try {
      final repo = ChatConversationsRepository(Supabase.instance.client);
      final id = _isGroup
          ? await repo.createGroupWithMembers(
              _selectedGroupIds.toList(),
              name: l10n.chat_group_default_name,
            )
          : await repo.createOrOpenDm(_selectedDmUserId!);
      ref.invalidate(chatConversationsListProvider);
      if (!mounted) return;
      context.go(AppRoutes.dmChatLocation(id));
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.chat_add_users_create_error)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  bool get _canSubmit {
    if (_submitting) return false;
    if (_isGroup) return _selectedGroupIds.isNotEmpty;
    return _selectedDmUserId != null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chat_add_users_title),
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: l10n.chat_add_users_search_hint,
                hintStyle: theme.textTheme.bodyMedium,
                prefixIcon: Icon(
                  Symbols.search_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          unawaited(_loadUsers());
                        },
                        icon: Icon(
                          Symbols.close_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        tooltip:
                            MaterialLocalizations.of(context).closeButtonTooltip,
                      )
                    : null,
                filled: true,
                fillColor: colorScheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: colorScheme.primary),
                  )
                : _loadError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.chat_add_users_load_error,
                            style: theme.textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _users.isEmpty
                        ? Center(
                            child: Text(
                              l10n.chat_add_users_empty,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _users.length,
                            itemBuilder: (context, index) {
                              final u = _users[index];
                              final title =
                                  (u.name?.trim().isNotEmpty ?? false)
                                      ? u.name!.trim()
                                      : (u.handle?.trim().isNotEmpty ?? false)
                                          ? '@${u.handle!.trim()}'
                                          : l10n.chat_dm_peer_unknown;
                              final subtitle = (u.name?.trim().isNotEmpty ??
                                          false) &&
                                      (u.handle?.trim().isNotEmpty ?? false)
                                  ? '@${u.handle!.trim()}'
                                  : null;

                              if (_isGroup) {
                                final checked = _selectedGroupIds.contains(u.id);
                                return CheckboxListTile(
                                  value: checked,
                                  onChanged: (v) {
                                    setState(() {
                                      if (v == true) {
                                        _selectedGroupIds.add(u.id);
                                      } else {
                                        _selectedGroupIds.remove(u.id);
                                      }
                                    });
                                  },
                                  secondary: _PickerUserAvatar(iconPath: u.icon),
                                  title: Text(title),
                                  subtitle: subtitle != null
                                      ? Text(subtitle)
                                      : null,
                                );
                              }

                              final selected = _selectedDmUserId == u.id;
                              return ListTile(
                                onTap: () =>
                                    setState(() => _selectedDmUserId = u.id),
                                leading: _PickerUserAvatar(iconPath: u.icon),
                                title: Text(title),
                                subtitle: subtitle != null
                                    ? Text(subtitle)
                                    : null,
                                trailing: Icon(
                                  selected
                                      ? Symbols.check_circle_rounded
                                      : Symbols.radio_button_unchecked_rounded,
                                  color: selected
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 51,
            child: ElevatedButton(
              onPressed: _canSubmit ? _submit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: _submitting
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : Text(
                      l10n.chat_add_users_create,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerUserAvatar extends StatelessWidget {
  const _PickerUserAvatar({this.iconPath});

  final String? iconPath;

  static const double _radius = 22;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final trimmed = iconPath?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return CircleAvatar(
        radius: _radius,
        backgroundColor: colorScheme.surfaceContainerHighest,
        child: Icon(
          Symbols.person_rounded,
          fill: 1,
          color: colorScheme.onSurfaceVariant,
        ),
      );
    }

    return FutureBuilder<String>(
      future: SupabaseSignedUrlRepository.signedUrl(
        bucket: 'post_images',
        objectPath: trimmed,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return CircleAvatar(
            radius: _radius,
            backgroundImage: NetworkImage(snapshot.data!),
          );
        }
        if (snapshot.hasError) {
          return CircleAvatar(
            radius: _radius,
            backgroundColor: colorScheme.surfaceContainerHighest,
            child: Icon(
              Symbols.person_rounded,
              fill: 1,
              color: colorScheme.onSurfaceVariant,
            ),
          );
        }
        return CircleAvatar(
          radius: _radius,
          backgroundColor: colorScheme.surfaceContainerHighest,
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    );
  }
}
