import 'dart:convert';
import 'dart:io';

import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/operation/generate_ai/helper/agent_tool.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

const String _kGeminiModel = 'gemini-2.5-flash';

final GenerativeModel _geminiModel = GenerativeModel(
  model: _kGeminiModel,
  apiKey: dotenv.env['GEMINI_API_KEY']!,
);

/// Streams Gemini responses for the given prompt and images, with optional history and summary.
Future<GenerateContentResponse> geminiGenerateContent(
  String prompt,
  List<MultiImageFile> images, {
  List<AgentMessage>? history,
  String? summary,
}) async {
  final parts = await _buildCurrentParts(prompt, images);
  final historyContent = _buildHistoryContent(history, summary);
  final chat = _geminiModel.startChat(history: historyContent);
  final content = Content.multi(parts);
  final response = await chat.sendMessage(content);
  return response;
}

const String _composerSystemInstruction = '''
You are a helpful, polite, and intelligent AI assistant.
Follow these rules when responding:
1. Always structure your responses clearly using Markdown (e.g., headings, bullet points, bold text).
2. When mentioning places, explicitly include the place name, address, and any key details.
3. Be concise but informative. Do not output raw JSON.
4. If you have tool results, incorporate them naturally into your response.
''';

/// Streams Gemini responses (for real-time UI updates).
///
/// When [toolResultsContext] is provided, it is prepended to the prompt so the
/// model can use tool execution results when composing a response.
Stream<GenerateContentResponse> geminiGenerateContentStream(
  String prompt,
  List<MultiImageFile> images, {
  List<AgentMessage>? history,
  String? summary,
  String? toolResultsContext,
  String? contextInfo,
}) async* {
  final contextStr = (contextInfo != null && contextInfo.isNotEmpty)
      ? '\nContext info:\n$contextInfo\n'
      : '';
  final effectivePrompt = (toolResultsContext != null &&
          toolResultsContext.isNotEmpty)
      ? '$_composerSystemInstruction$contextStr\n\nYou have the following tool results:\n$toolResultsContext\n\nBased on these and the user\'s message, respond naturally.\n\nUser message:\n$prompt'
      : '$_composerSystemInstruction$contextStr\n\nUser message:\n$prompt';
  final parts = await _buildCurrentParts(effectivePrompt, images);
  final historyContent = _buildHistoryContent(history, summary);
  final chat = _geminiModel.startChat(history: historyContent);
  final content = Content.multi(parts);
  yield* chat.sendMessageStream(content);
}

Future<List<Part>> _buildCurrentParts(
    String prompt, List<MultiImageFile> images) async {
  final List<Part> currentParts = [];
  if (prompt.isNotEmpty) currentParts.add(TextPart(prompt));
  for (final file in images) {
    final bytes = await File(file.path).readAsBytes();
    currentParts.add(DataPart('image/jpeg', bytes));
  }
  return currentParts;
}

List<Content> _buildHistoryContent(
    List<AgentMessage>? history, String? summary) {
  final List<Content> historyContent = [];

  if (summary != null && summary.isNotEmpty) {
    historyContent.add(
        Content('user', [TextPart('User preferences and context:\n$summary')]));
    historyContent.add(Content('model',
        [TextPart('Understood. I will keep these preferences in mind.')]));
  }

  if (history != null) {
    for (final msg in history) {
      if (msg.message.isNotEmpty) {
        historyContent.add(Content('user', [TextPart(msg.message)]));
      }
      final response = msg.response;
      if (response != null && response.isNotEmpty) {
        historyContent.add(Content('model', [TextPart(response)]));
      }
    }
  }

  return historyContent;
}

/// Generates a short title for a chat based on the first user message.
Future<String?> geminiGenerateChatTitle(String firstMessage) async {
  if (firstMessage.isEmpty) return null;

  final model = GenerativeModel(
    model: _kGeminiModel,
    apiKey: dotenv.env['GEMINI_API_KEY']!,
  );

  final prompt =
      'Summarize the following message into a short title (max 20 characters, no quotes):\n\n$firstMessage';
  final content = [Content.text(prompt)];

  try {
    final response = await model.generateContent(content);
    return response.text?.trim();
  } catch (e) {
    return null;
  }
}

const String _analyzeInputSystemPrompt = '''
Analyze the user's input and return a JSON object with a "tool_calls" array.

Available tools:
- search_place: Search for places. Args: area (string), keywords (array of strings), context (string, optional).
- get_weather: Get weather. Args: either (latitude, longitude) or place_name.

Rules:
- Return tool_calls for each tool that is needed. When both are needed (e.g. "東京駅と東京駅の天気を教えて" / "Tell me about Tokyo Station and its weather"), include BOTH in tool_calls.
- If no tools are needed (e.g. greeting, general question), return tool_calls: [] and optionally set directReply.
- Use memoryUpdate only for explicit preference updates.
''';

/// Analyzes user input via Gemini with responseSchema and returns tool calls to execute.
Future<AnalysisResult> geminiAnalyzeInput({
  required String text,
  required List<MultiImageFile> images,
  List<AgentMessage>? history,
  String? summary,
  String? contextInfo,
}) async {
  final model = GenerativeModel(
    model: _kGeminiModel,
    apiKey: dotenv.env['GEMINI_API_KEY']!,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: AgentTools.analysisResponseSchema,
    ),
  );

  final contextStr = (contextInfo != null && contextInfo.isNotEmpty)
      ? '\nContext info:\n$contextInfo\n'
      : '';
  final prompt = '$_analyzeInputSystemPrompt$contextStr\nUser message:\n$text';
  final parts = await _buildCurrentParts(prompt, images);
  final historyContent = _buildHistoryContent(history, summary);
  final chat = model.startChat(history: historyContent);
  final content = Content.multi(parts);

  try {
    final response = await chat.sendMessage(content);
    final jsonText = response.text?.trim();
    if (jsonText == null || jsonText.isEmpty) {
      throw Exception('Empty response from model');
    }

    final decoded = jsonDecode(jsonText) as Map<String, dynamic>?;
    if (decoded == null) {
      throw Exception('Failed to decode response');
    }

    final toolCallsRaw = decoded['tool_calls'];
    final toolCalls = <ToolCall>[];
    if (toolCallsRaw is List) {
      for (final item in toolCallsRaw) {
        if (item is Map<String, dynamic>) {
          final name = item['name'] as String?;
          final args = item['args'];
          if (name != null && args is Map<String, dynamic>) {
            toolCalls.add(ToolCall(name: name, args: args));
          } else if (name != null && args is Map) {
            // JSON 由来で Map<dynamic,dynamic> の場合に正規化
            toolCalls.add(
              ToolCall(
                name: name,
                args: Map<String, dynamic>.from(args),
              ),
            );
          }
        }
      }
    }

    final memoryUpdate = decoded['memoryUpdate'] as Map<String, dynamic>?;
    final directReply = decoded['directReply'] as String?;

    return AnalysisResult(
      toolCalls: toolCalls,
      memoryUpdate: memoryUpdate,
      directReply: directReply?.isNotEmpty == true ? directReply : null,
    );
  } catch (e) {
    throw Exception('Failed to analyze input: $e');
  }
}
