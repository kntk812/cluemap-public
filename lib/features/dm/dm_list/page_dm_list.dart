import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/dm/chat_conversations_repository.dart';
import 'package:cluemap/features/dm/chat_list_provider.dart';
import 'package:cluemap/features/dm/dm_list/dm_list_actions.dart';
import 'package:cluemap/features/dm/dm_list/dm_list_utils.dart';
import 'package:cluemap/features/dm/dm_list/header_dm_list.dart';
import 'package:cluemap/features/dm/dm_list/widget_dm_list_empty.dart';
import 'package:cluemap/features/dm/dm_list/widget_folder_item.dart';
import 'package:cluemap/features/dm/widget_chat_list_item.dart';
import 'package:cluemap/shared/l10n/app_localizations_context.dart';
import 'package:cluemap/shared/page_router.dart';

/// Explorer (Folder) view for chat conversations.
class DmListPage extends ConsumerWidget {
  const DmListPage({
    super.key,
    this.folderId,
    this.folderName,
  });

  final String? folderId;
  final String? folderName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final async = ref.watch(chatExplorerSectionsProvider);
    final profile = ref.watch(profileProvider).valueOrNull;
    final handleTitle =
        handleDisplayTitle(profile?.handle, l10n.dm_list_title);
    final isFolderDetail = folderId != null && folderId!.isNotEmpty;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: HeaderDmList(
        isFolderDetail: isFolderDetail,
        folderName: folderName,
        handleTitle: handleTitle,
        onBackPressed: isFolderDetail
            ? () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.dm);
                }
              }
            : null,
      ),
      body: async.when(
        data: (sections) {
          final folderSections =
              sections.where((s) => s.folder != null).toList();
          final uncategorizedConversations = sections
              .where((s) => s.folder == null)
              .expand((s) => s.conversations)
              .toList();
          ChatExplorerSection? selectedFolderSection;
          if (isFolderDetail) {
            for (final section in folderSections) {
              if (section.folder!.id == folderId) {
                selectedFolderSection = section;
                break;
              }
            }
          }

          if (isFolderDetail && selectedFolderSection == null) {
            return ChatListEmpty(
              title: l10n.chat_list_load_error,
              body: l10n.chat_list_retry,
            );
          }

          final conversations = isFolderDetail
              ? selectedFolderSection!.conversations
              : uncategorizedConversations;
          final hasFolderCards = !isFolderDetail && folderSections.isNotEmpty;
          final isEmptyRoot = !hasFolderCards && conversations.isEmpty;
          if (isEmptyRoot || (isFolderDetail && conversations.isEmpty)) {
            return RefreshIndicator(
              onRefresh: () => _refresh(ref),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ChatListEmpty(
                      title: isFolderDetail
                          ? l10n.chat_folder_empty
                          : l10n.chat_list_empty_title,
                      body: isFolderDetail
                          ? l10n.dm_folder_item_subtitle
                          : l10n.chat_list_empty_body,
                    ),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (hasFolderCards)
                  SliverList.separated(
                    itemCount: folderSections.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final folderSection = folderSections[index];
                      final folder = folderSection.folder!;
                      return FolderListItem(
                        title: folder.name,
                        subtitle: l10n.dm_folder_item_count(
                          folderSection.conversations.length,
                        ),
                        onTap: () => context.push(
                          AppRoutes.dmFolderLocation(
                            folderId: folder.id,
                            folderName: folder.name,
                          ),
                        ),
                        onLongPress: () => onFolderMenuSelected(
                          context,
                          ref,
                          folder,
                          DmFolderMenuAction.delete,
                        ),
                      );
                    },
                  ),
                if (hasFolderCards && conversations.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                      child: Text(
                        l10n.chat_tab_talk,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                if (conversations.isNotEmpty)
                  SliverList.separated(
                    itemCount: conversations.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final row = conversations[index];
                      final localeName =
                          Localizations.localeOf(context).toString();
                      final timeLabel =
                          formatDmListTime(localeName, row.lastMessageAt);
                      return WidgetChatListItem(
                        l10n: l10n,
                        row: row,
                        timeLabel: timeLabel,
                        onTap: () => context.push(
                          AppRoutes.dmChatLocation(row.id),
                        ),
                      );
                    },
                  ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 32),
                ),
              ],
            ),
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(color: colorScheme.primary),
        ),
        error: (_, __) {
          final cachedAsync = ref.watch(chatConversationsListProvider);
          final cached =
              cachedAsync.valueOrNull ?? const <ChatConversationRow>[];
          if (cached.isNotEmpty) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(
                    l10n.chat_sync_failed_showing_cached,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _refresh(ref),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: cached.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: colorScheme.outlineVariant,
                      ),
                      itemBuilder: (context, index) {
                        final row = cached[index];
                        final localeName =
                            Localizations.localeOf(context).toString();
                        final timeLabel =
                            formatDmListTime(localeName, row.lastMessageAt);
                        return WidgetChatListItem(
                          l10n: l10n,
                          row: row,
                          timeLabel: timeLabel,
                          onTap: () => context.push(
                            AppRoutes.dmChatLocation(row.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          }
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.chat_list_load_error,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(chatExplorerSectionsProvider),
                    child: Text(l10n.chat_list_retry),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Future<void> _refresh(WidgetRef ref) {
    return ref.refresh(chatExplorerSectionsProvider.future);
  }
}
