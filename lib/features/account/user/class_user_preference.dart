/// Memory Bank: チャットから抽出された「事実・好み」の断片
class UserPreferenceMemory {
  final String id;

  /// AIによる解釈（要約）: "静かな作業環境を好む"
  final String summarizedFact;

  /// 関連キーワード: ["作業", "静か", "リモートワーク"]
  final List<String> keywords;

  /// keywords をベクトル化したもの。これを使って RAG をかける（入口）。
  final List<double> vectors;

  /// 【重要】根拠（エビデンス）へのリンク
  /// この好みの元になった AgentMessageVector, 投稿(Post), トークのIDを格納
  final List<String> sourceIds;

  final DateTime createdAt;

  UserPreferenceMemory({
    required this.id,
    required this.summarizedFact,
    required this.keywords,
    required this.vectors,
    required this.sourceIds,
    required this.createdAt,
  });
}

class UserPreference {
  /// 1. 静的プロファイル（変わらない事実）
  final String preferredLanguage;
  final List<String> dietaryRestrictions; // アレルギー等

  /// 2. AIが生成する動的サマリ（プロンプト注入用）
  /// 定期的に Memory Bank から再生成される「現在の私」の要約
  final String profileSummary; // e.g. "週末は渋谷で作業、静かなカフェと和食を好む。"

  /// 3. 抽出された「好み・事実」の索引 (Semantic Index)
  /// すべての履歴を検索するのは重いため、AIが「このキーワードで検索すれば、この人のことがわかる」という目次を持つ
  final List<UserPreferenceMemory> memories;

  final DateTime updatedAt;

  UserPreference({
    required this.preferredLanguage,
    required this.dietaryRestrictions,
    required this.profileSummary,
    required this.memories,
    required this.updatedAt,
  });
}
