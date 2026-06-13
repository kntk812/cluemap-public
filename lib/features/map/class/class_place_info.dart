import 'package:cluemap/features/post/class_post.dart';

class PlaceInfo {
  /// Place の ID（Place.id と一致させる）
  final String id;

  /// 月ごとの投稿データ
  final List<MonthlyPostsData> monthlyPostsData;

  /// star の平均値
  final double averageStars;

  /// star の総数
  final int totalStars;

  /// star の付いた投稿の総数
  final int ratedPostCount;

  /// 星ごとの件数 (1〜5)
  final Map<int, int> starsCountByValue;
  /// 場所特有のメタデータ。
  /// キーをキーワード（例: "newspaper", "wifi"）にして、
  /// その中に 5W1H の情報を詰め込む。
  /// 
  /// 例:
  //   {
  //   "opening_hours": {
  //     "val": {
  //       "mon": "10:00-21:00",
  //       "tue": "10:00-21:00",
  //       "closed": ["thu"]
  //     },
  //     "type": "when",
  //     "ref_post_id": "post_001", // 誰の投稿からこの時間が判明したか
  //     "last_updated": "2024-03-08"
  //   },
  //   "menu": {
  //     "val": [
  //       { "name": "カフェラテ", "price": 550 },
  //       { "name": "チーズケーキ", "price": 650 }
  //     ],
  //     "type": "what",
  //     "ref_post_id": "post_002"
  //   },
  //   "station": {
  //     "val": "渋谷駅",
  //     "type": "where",
  //     "ref_post_id": "post_003"
  //   },
  //   "genre_tags": {
  //     "val": ["cafe", "shopping_mall"],
  //     "type": "what"
  //   },
  //   "newspaper": { // あなたが書きたかった「新聞」の例
  //     "val": "1F売店で購入可能",
  //     "type": "where",
  //     "ref_post_id": "post_004"
  //   }
  // }
  final Map<String, dynamic> metadata;

  PlaceInfo({
    required this.id,
    required this.monthlyPostsData,
    required this.averageStars,
    required this.totalStars,
    required this.ratedPostCount,
    required this.starsCountByValue,
    required this.metadata,
  });
}

class MonthlyPostsData {
  final int yearMonth;
  final List<Post> posts;
  final double averageStars;
  final int totalStars;
  final int ratedPostCount;

  MonthlyPostsData({
    required this.yearMonth,
    required this.posts,
    required this.averageStars,
    required this.totalStars,
    required this.ratedPostCount,
  });
}

// 将来的にWikipediaのような知識を保存するためのクラス
// class WordKnowledge {
//   final String id;
//   final String keyword;
//   // カテゴリやタグ（日本, 公園, カフェ等）
//   final List<String> tags;
//   // {"where": "1F", "when": "06:00-"}
//   final Map<String, dynamic> metadata;

//   WordKnowledge({
//     required this.id,
//     required this.keyword,
//     required this.tags,
//     required this.metadata,
//   });
// }
