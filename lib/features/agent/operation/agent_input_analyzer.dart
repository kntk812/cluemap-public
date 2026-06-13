import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/features/agent/operation/generate_ai/gemini/generate_by_gemini.dart';
import 'package:cluemap/features/agent/operation/generate_ai/helper/agent_tool.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

/// Analyzes user input via Gemini and returns tool calls, memory update, or direct reply.
Future<AnalysisResult> analyzeAgentInput({
  required String text,
  required List<MultiImageFile> images,
  List<AgentMessage>? history,
  String? summary,
  String? contextInfo,
}) async {
  return geminiAnalyzeInput(
    text: text,
    images: images,
    history: history,
    summary: summary,
    contextInfo: contextInfo,
  );
}
