import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/operation/agent_chat_coordinator.dart';
import 'package:cluemap/features/agent/operation/generate_ai/helper/agent_tool.dart';
import 'package:cluemap/features/agent/operation/generate_ai/gemini/generate_by_gemini.dart';
import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/map/class/class_place.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Agentシートからのメッセージ送信を担当。ストリーミング・Isar保存・タイトル生成を含む。
Future<void> executeAgentSheetSend(
  WidgetRef ref, {
  required String chatId,
  required String text,
  required List<MultiImageFile> imageFiles,
  required void Function(AgentMessage) onStreamUpdate,
  required void Function() onComplete,
  required void Function() onError,
  required String errorMessage,
  void Function(List<ToolResult>)? onToolResults,
}) async {
  if (text.trim().isEmpty && imageFiles.isEmpty) return;

  // 新規送信時にピンをクリア
  ref.read(agentPlacesToShowProvider.notifier).state = [];

  await sendAgentMessage(
    ref,
    chatId: chatId,
    text: text,
    imageFiles: imageFiles,
  );

  final chats = ref.read(agentChatsProvider);
  if (!chats.any((c) => c.id == chatId)) {
    onComplete();
    return;
  }

  final chat = chats.lastWhere((c) => c.id == chatId);
  if (chat.messages.isEmpty) {
    onComplete();
    return;
  }

  final lastIndex = chat.messages.length - 1;
  final lastMsg = chat.messages[lastIndex];
  AgentMessage? finalMessage;

  try {
    await for (final updated in AgentChatCoordinator.sendMessage(
      text: text,
      images: imageFiles,
      chat: chat,
      userMessage: lastMsg,
      onToolResults: (results) {
        _applySearchPlaceResults(ref, results);
        onToolResults?.call(results);
      },
      errorMessage: errorMessage,
    )) {
      finalMessage = updated;
      onStreamUpdate(updated);
    }
    // Save final response to Isar
    if (finalMessage != null) {
      final isar = ref.read(isarProvider);
      if (isar != null) {
        await isar.writeTxn(() async {
          await isar.agentMessages.put(finalMessage!);
        });
        // If the title is not set and this is the first exchange, try to generate a title
        if (chat.title.isEmpty && chat.messages.length <= 2) {
          // execute asynchronously (do not block the UI thread)
          geminiGenerateChatTitle(text).then((title) {
            if (title != null && title.isNotEmpty) {
              isar.writeTxn(() async {
                chat.title = title;
                await isar.agentChats.put(chat);
              });
            }
          });
        }
      }
    }
  } catch (e) {
    onError();
  } finally {
    onComplete();
  }
}

void _applySearchPlaceResults(WidgetRef ref, List<ToolResult> results) {
  final places = <MapPlace>[];
  for (final r in results) {
    if (r.toolName != 'search_place') continue;
    final dataPlaces = r.data['places'];
    if (dataPlaces is! List) continue;
    for (final p in dataPlaces) {
      if (p is! Map) continue;
      final lat = (p['lat'] as num?)?.toDouble();
      final lng = (p['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      final mapboxId = (p['mapboxId'] ?? p['id'])?.toString() ?? '';
      final name = (p['name'] ?? p['title'])?.toString() ?? '';
      final subTitle = (p['subTitle'] ?? '')?.toString() ?? '';
      final point = Point(
        coordinates: Position(lng, lat),
      );
      places.add(MapPlace.fromPoint(
        id: '',
        mapboxId: mapboxId,
        point: point,
        name: name,
        category: '',
        subTitle: subTitle,
      ));
    }
  }
  ref.read(agentPlacesToShowProvider.notifier).state = places;
}
