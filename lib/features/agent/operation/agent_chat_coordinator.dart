import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/operation/agent_input_analyzer.dart';
import 'package:cluemap/features/agent/operation/agent_response_composer.dart';
import 'package:cluemap/features/agent/operation/agent_tool_executor.dart';
import 'package:cluemap/features/agent/operation/generate_ai/helper/agent_tool.dart';
import 'package:cluemap/features/agent/operation/generate_ai/gemini/generate_by_gemini.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

// -----------------------------------------------------------------------------
// file_system.md: agent_chat_coordinator — Facade for chat flow
// -----------------------------------------------------------------------------
// Flow: 1.Analyzer → 2.Executor → 3.Composer → 4.PostProcess. Currently streams Gemini.
class AgentChatCoordinator {
  /// Set to true to use the new pipeline (Analyzer → Executor → Composer).
  static const bool _useNewPipeline = true;

  /// Accepts user input (text + images), yields the same [userMessage] with [response]
  /// updated as the agent reply streams. Caller should append the first yield to chat
  /// and replace the last message on subsequent yields.
  static Stream<AgentMessage> sendMessage({
    required String text,
    required List<MultiImageFile> images,
    required AgentChat chat,
    required AgentMessage userMessage,
    void Function(List<ToolResult>)? onToolResults,
    required String errorMessage,
  }) async* {
    if (_useNewPipeline) {
      yield* _streamNewPipeline(
        text: text,
        images: images,
        chat: chat,
        userMessage: userMessage,
        onToolResults: onToolResults,
        errorMessage: errorMessage,
      );
    } else {
      yield* _streamLegacy(text, images, chat, userMessage,
          errorMessage: errorMessage);
    }
  }

  static Stream<AgentMessage> _streamNewPipeline({
    required String text,
    required List<MultiImageFile> images,
    required AgentChat chat,
    required AgentMessage userMessage,
    void Function(List<ToolResult>)? onToolResults,
    required String errorMessage,
  }) async* {
    try {
      final history = chat.messages.length > 1
          ? chat.messages.sublist(0, chat.messages.length - 1)
          : <AgentMessage>[];
      final limited =
          history.length > 10 ? history.sublist(history.length - 10) : history;

      String contextInfo = '';
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 5),
          ),
        );
        contextInfo = 'User current location: lat ${pos.latitude}, lng ${pos.longitude}';
      } catch (_) {
        // Ignored
      }

      final analysis = await analyzeAgentInput(
        text: text,
        images: images,
        history: limited,
        summary: chat.summary.isEmpty ? null : chat.summary,
        contextInfo: contextInfo,
      );

      final results = await AgentToolExecutor.execute(analysis.toolCalls, ref: null);
      onToolResults?.call(results);

      yield* AgentResponseComposer.compose(
        text: text,
        images: images,
        chat: chat,
        userMessage: userMessage,
        analysisResult: analysis,
        toolResults: results,
        contextInfo: contextInfo,
      );
    } catch (e, st) {
      if (kDebugMode) {
        developer.log('Agent generation error', error: e, stackTrace: st);
      }
      yield AgentMessage(
        id: userMessage.id,
        userId: userMessage.userId,
        message: userMessage.message,
        imageFiles: userMessage.imageFiles,
        response: errorMessage,
        sendAt: userMessage.sendAt,
        isError: true,
      );
    }
  }

  static Stream<AgentMessage> _streamLegacy(
    String text,
    List<MultiImageFile> images,
    AgentChat chat,
    AgentMessage userMessage, {
    required String errorMessage,
  }) async* {
    try {
      final history = chat.messages.length > 1
          ? chat.messages.sublist(0, chat.messages.length - 1)
          : <AgentMessage>[];
      final limited =
          history.length > 10 ? history.sublist(history.length - 10) : history;

      String accumulated = '';
      await for (final response in geminiGenerateContentStream(
        text,
        images,
        history: limited,
        summary: chat.summary.isEmpty ? null : chat.summary,
      )) {
        accumulated += response.text ?? '';
        yield AgentMessage(
          id: userMessage.id,
          userId: userMessage.userId,
          message: userMessage.message,
          imageFiles: userMessage.imageFiles,
          response: accumulated,
          sendAt: userMessage.sendAt,
        );
      }
    } catch (e, st) {
      if (kDebugMode) {
        developer.log('Agent generation error (legacy)',
            error: e, stackTrace: st);
      }
      yield AgentMessage(
        id: userMessage.id,
        userId: userMessage.userId,
        message: userMessage.message,
        imageFiles: userMessage.imageFiles,
        response: errorMessage,
        sendAt: userMessage.sendAt,
        isError: true,
      );
    }
  }
}
