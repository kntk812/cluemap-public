import 'package:cluemap/features/agent/class/class_agent_chat.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/operation/generate_ai/gemini/generate_by_gemini.dart';
import 'package:cluemap/features/agent/operation/generate_ai/helper/agent_tool.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

/// Composes the final agent reply from analysis and tool results.
class AgentResponseComposer {
  static Stream<AgentMessage> compose({
    required String text,
    required List<MultiImageFile> images,
    required AgentChat chat,
    required AgentMessage userMessage,
    required AnalysisResult analysisResult,
    required List<ToolResult> toolResults,
    String? contextInfo,
  }) async* {
    final history = chat.messages.length > 1
        ? chat.messages.sublist(0, chat.messages.length - 1)
        : <AgentMessage>[];
    final limited =
        history.length > 10 ? history.sublist(history.length - 10) : history;

    final toolResultsContext = _formatToolResults(toolResults);

    final stopwatch = Stopwatch()..start();
    String accumulated = '';
    await for (final response in geminiGenerateContentStream(
      text,
      images,
      history: limited,
      summary: chat.summary.isEmpty ? null : chat.summary,
      toolResultsContext:
          toolResultsContext.isEmpty ? null : toolResultsContext,
      contextInfo: contextInfo,
    )) {
      accumulated += response.text ?? '';
      if (stopwatch.elapsedMilliseconds >= 100) {
        yield AgentMessage(
          id: userMessage.id,
          userId: userMessage.userId,
          message: userMessage.message,
          imageFiles: userMessage.imageFiles,
          response: accumulated,
          sendAt: userMessage.sendAt,
        );
        stopwatch.reset();
      }
    }
    
    if (accumulated.isEmpty) {
      throw Exception('Empty response from AI');
    }

    // Yield the final complete message
    yield AgentMessage(
      id: userMessage.id,
      userId: userMessage.userId,
      message: userMessage.message,
      imageFiles: userMessage.imageFiles,
      response: accumulated,
      sendAt: userMessage.sendAt,
    );
  }

  static String _formatToolResults(List<ToolResult> results) {
    if (results.isEmpty) return '';
    final buffer = StringBuffer();
    buffer.writeln('Tool Execution Results:');
    for (final r in results) {
      buffer.writeln('- ${r.toolName}:');
      if (r.toolName == 'search_place') {
        final places = r.data['places'];
        if (places is List && places.isNotEmpty) {
          buffer.writeln('  Found ${places.length} places:');
          for (var p in places) {
            if (p is Map) {
              final name = p['name'] ?? p['title'] ?? 'Unknown';
              final subtitle = p['subTitle'] ?? '';
              buffer.writeln('    * $name ($subtitle)');
            }
          }
        } else {
          buffer.writeln('  No places found.');
        }
      } else {
        buffer.writeln('  Data: ${r.data}');
      }
    }
    return buffer.toString();
  }
}
