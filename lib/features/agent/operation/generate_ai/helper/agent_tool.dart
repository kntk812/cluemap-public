import 'package:google_generative_ai/google_generative_ai.dart';

/// Function-calling / tool definitions for the Input Analyzer (JSON Schema etc.).
class AgentTools {
  AgentTools._();

  /// Gemini [FunctionDeclaration]s for search_place and get_weather.
  /// Used when calling Gemini with tools (e.g. [Tool] or responseSchema).
    static List<FunctionDeclaration> get functionDeclarations => [
        FunctionDeclaration(
          'search_place',
          'Search for places in an area using keywords. Returns place results with coordinates.',
          _searchPlaceParameters,
        ),
        FunctionDeclaration(
          'get_weather',
          'Get current weather for a location. Provide either (latitude, longitude) or place_name.',
          _getWeatherParameters,
        ),
      ];

  /// Parameter schemas for each tool, in the same order as [functionDeclarations].
  /// Used by geminiAnalyzeInput to build tool_calls response schema.
  static List<Schema> get toolSchemas => [
        _searchPlaceParameters,
        _getWeatherParameters,
      ];

  /// Schema for the Input Analyzer JSON output (tool_calls array format).
  /// Used with GenerationConfig.responseSchema for geminiAnalyzeInput.
  static Schema get analysisResponseSchema => Schema.object(
        description:
            'Analysis result: tool_calls to invoke, optional memoryUpdate, optional directReply',
        properties: {
          'tool_calls': Schema.array(
            description: 'List of tool invocations. Include both when needed (e.g. place + weather)',
            items: _toolCallItemSchema,
          ),
          'memoryUpdate': Schema.object(
            description: 'Optional user preference or memory update',
            properties: {},
            requiredProperties: [],
            nullable: true,
          ),
          'directReply': Schema.string(
            description: 'Optional direct reply when no tools are needed',
            nullable: true,
          ),
        },
        requiredProperties: ['tool_calls'],
      );

  static final _toolCallItemSchema = Schema.object(
    description: 'Single tool invocation',
    properties: {
      'name': Schema.enumString(
        description: 'Tool name',
        enumValues: ['search_place', 'get_weather'],
      ),
      'args': Schema.object(
        description:
            'Tool arguments. For search_place: area, keywords, context. For get_weather: latitude/longitude or place_name.',
        properties: {
          'area': Schema.string(description: 'Area for search_place', nullable: true),
          'keywords': Schema.array(items: Schema.string(), nullable: true),
          'context': Schema.string(nullable: true),
          'latitude': Schema.number(nullable: true),
          'longitude': Schema.number(nullable: true),
          'place_name': Schema.string(nullable: true),
        },
        requiredProperties: [],
      ),
    },
    requiredProperties: ['name', 'args'],
  );

  static final _searchPlaceParameters = Schema.object(
    description: 'Parameters for place search',
    properties: {
      'area': Schema.string(
        description: 'Geographic area or location name to search in (e.g. "Tokyo", "Shibuya")',
      ),
      'keywords': Schema.array(
        description: 'Search keywords (e.g. "cafe", "restaurant")',
        items: Schema.string(),
      ),
      'context': Schema.string(
        description: 'Optional additional context for the search',
        nullable: true,
      ),
    },
    requiredProperties: ['area', 'keywords'],
  );

  static final _getWeatherParameters = Schema.object(
    description:
        'Either (latitude, longitude) or place_name. Use lat/lng for coordinates, or place_name for a location.',
    properties: {
      'latitude': Schema.number(
        description: 'Latitude (use together with longitude)',
        nullable: true,
      ),
      'longitude': Schema.number(
        description: 'Longitude (use together with latitude)',
        nullable: true,
      ),
      'place_name': Schema.string(
        description: 'Place name to look up (alternative to latitude/longitude)',
        nullable: true,
      ),
    },
    requiredProperties: [],
  );
}

/// A single tool invocation requested by the Input Analyzer.
class ToolCall {
  ToolCall({required this.name, required this.args});

  final String name;
  final Map<String, dynamic> args;
}

/// Result of executing a tool.
class ToolResult {
  ToolResult({required this.toolName, required this.data});

  final String toolName;
  final Map<String, dynamic> data;
}

/// Output of the Input Analyzer: tool calls, optional memory update, optional direct reply.
class AnalysisResult {
  AnalysisResult({
    required this.toolCalls,
    this.memoryUpdate,
    this.directReply,
  });

  final List<ToolCall> toolCalls;
  final Map<String, dynamic>? memoryUpdate;
  final String? directReply;
}
