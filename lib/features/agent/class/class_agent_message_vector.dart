/// RAG: vectorized representation of a message for semantic search.
/// Populated from InputAnalyzer output; used for filtering and retrieval.
class AgentMessageVector {
  AgentMessageVector({
    required this.messageId,
    required this.summary,
    required this.vector,
    required this.sendAt,
    this.metadata = const {},
  });

  final String messageId;
  /// InputAnalyzer result (and its vectorization).
  final String summary;
  final List<double> vector;
  final DateTime sendAt;
  /// extractedArea / location / extractedCategories / hasImage / extractedKeywords
  final Map<String, dynamic> metadata;
}
