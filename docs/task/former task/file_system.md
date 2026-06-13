# memo

map 

chat 

chat_operations.dart
chat_helper.dart

sheetは、modalで表示するもの

## scheme
- component/
   - image/
      - [ ] sheet_gallery.dart
      - [x] page_camera.dart (`lib/shared/image/page_camera.dart`)
      - [x] class_multi_image_file.dart (`lib/shared/image/class_multi_image_file.dart`)
      <!-- multiは複数の情報を持っているということ -->
      class MultiImageFile {
         - [x] <String> id;
         - [x] <String> path;
         <!-- あれば AIで画像から取得した説明 -->
         - [x] <String?> description;
         - [x] <LatLng?> location;
         - [x] <DateTime?> takenAt;
      }
   - input_area/
      - [x] input_area.dart (`lib/features/agent/component/input_area/input_area.dart`)
      - [ ] sheet_input_action.dart

## User ファイル
- class/
   - [x] class_user.dart (`lib/features/account/user/class_user.dart`) <!-- 自分だけでなく、他ユーザーの好みなども把握する。 -->
   class User {
      - [x] <String> id;
      - [x] <String> name;
      - [x] <String> icon; <!-- ユーザーアイコンファイル等 -->
      - [x] <DateTime> birthdate;
      - [x] <UserPreference> preference;
      <!-- メモリは userId をキーに DB（ベクトルDB等）から取得する疎結合な形。memoryKey は持たない。 -->
   }

   - [x] class_user_preference.dart (`lib/features/account/user/class_user_preference.dart`)
   class UserPreference {
      <!-- 1. 静的プロファイル（変わらない事実） -->
      - [ ] <String> preferredLanguage;
      - [ ] List<String> dietaryRestrictions; // アレルギー等

      <!-- 2. AIが生成する動的サマリ（プロンプト注入用） -->
      <!-- 定期的に Memory Bank から再生成される「現在の私」の要約 -->
      - [ ] <String> profileSummary; // e.g. "週末は渋谷で作業、静かなカフェと和食を好む。"

      <!-- 3. 抽出された「好み・事実」の索引 (Semantic Index) -->
      <!-- すべての履歴を検索するのは重いため、AIが「このキーワードで検索すれば、この人のことがわかる」という目次を持つ -->
      - [ ] List<UserPreferenceMemory> memories;

      - [ ] <DateTime> updatedAt;
   }

   // Memory Bank: チャットから抽出された「事実・好み」の断片
   class UserPreferenceMemory {
      - [ ] <String> id;
      <!-- AIによる解釈（要約）: "静かな作業環境を好む" -->
      - [ ] <String> summarizedFact; 
      
      <!-- 関連キーワード: ["作業", "静か", "リモートワーク"] -->
      - [ ] List<String> keywords;
      <!-- keywords をベクトル化したもの。これを使って RAG をかける（入口）。 -->
      - [ ] List<double> vectors;

      <!-- 【重要】根拠（エビデンス）へのリンク -->
      <!-- この好みの元になった AgentMessageVector, 投稿(Post), トークのIDを格納 -->
      - [ ] List<String> sourceIds; 

      - [ ] <DateTime> createdAt;
   }

## Chat ファイル
- class/
   - [ ] class_chat.dart 
   abstract class ChatListItem {
      - [ ] <String> get id;
      - [ ] <String> get name;
      - [ ] List<String> get tags;
      - [ ] <MultiImageFile> get icon;
      - [ ] <DateTime> get updatedAt;
      - [ ] <String> get lastMessage;
   }

   class ChatFolder extends ChatListItem {
      @override
      - <String> id;
      - <String> name;
      - List<String> get tags;
      - <MultiImageFile> icon;
      - <String> lastMessage;
      - <DateTime> updatedAt;
      - List<ChatListItem> chatlist;
   }

   class Chat extends ChatListItem {
      @override
      - <String> id;
      - <String> name;
      - List<String> get tags;
      - <MultiImageFile> icon;
      - <String> lastMessage;
      - <DateTime> updatedAt;
      - <String> userId;
      - List<Message> messages;
   }

   class GroupChat extends ChatListItem {
      @override
      - <String> id;
      - <String> name;
      - List<String> get tags;
      - <MultiImageFile> icon;
      - <String> lastMessage;
      - <DateTime> updatedAt;
      - List<String> members;
      - List<Channel> channels;
   }

   class Channel {
      @override
      - <String> id;
      - <String> name;
      - List<String> members;
      - List<GroupMessage> messages;
   }

   - [ ] class_message.dart 
   class Message {
      - <String> id;
      - <String> userId;
      - <DateTime> updatedAt;
      - <bool> read;
      - Map<String, String> content;
   }

   class GroupMessage {
      - <String> id;
      - <String> userId;
      - <DateTime> updatedAt;
      <!-- 予約時間（ScheduledAt） -->
      - Map<String, String> content;
      <!-- String：userId -->
      - Map<String, bool> read;
      - List<GroupMessage> replies;
   }
- component/
   - [ ] overlay_chat_search_results.dart
   chat_list/
      - [x] page_chat_list.dart (`lib/features/chat/chat_list_page.dart`)
      - [ ] widget_chat_list_item.dart
   chat/
      <!-- ヘッダーにタブ -->
      - [ ] page_chat.dart
      - [ ] page_chat_setting.dart
      - [ ] widget_chat_message.dart
      <!-- scheme/component/input_area/を参考にする。 -->
      chat_input_area/
         - [ ] chat_input_area.dart
         <!-- Agentも開ける。-->
         - [ ] chat_modal.dart
         - [ ] sheet_chat_input_config.dart
   - operation/
      <!-- 初期化：サーバーからメッセージ受信・デバイス保存 -->
      - [ ] chat_initializer.dart
      <!-- データ取得・送信・既読・reply -->
      - [ ] chat_message.dart
      <!-- グループチャットでチャンネル作成 -->
      - [ ] chat_channel.dart
      <!-- ChatFolder作成 -->
      - [ ] chat_list.dart
      <!--大量のメッセージから、検索された単語を見つける。-->
      - [ ] chat_search.dart
      <!-- Function Callingの窓口 -->
      - [ ] chat_chat_operation_for_agent.dart

## Post ファイル
- class/
   - [x] class_post.dart (`lib/features/post/class_post.dart`)
   class Post {
      - [x] String id;
      - [x] String userId;
      - [x] DateTime postAt;
      - [x] DateTime updateAt;
      - [x] String postType;
      - [x] List<MultiImageFile> imageFiles;
      - [x] String content;
      - [x] List<String> tags;
   }

## Map　ファイル
<!-- sectionはhome_pageの一部だから -->
<!-- Mapのメイン -->
- [x] section_map.dart (`lib/features/map/section_map.dart`)
<!-- Map関連の定数・providerを格納 -->
- [x] state_map.dart (`lib/features/map/state_map.dart`)
- component/
   location/
      <!-- タップされた場所についてのシート -->
      - [x] sheet_location.dart -> `sheet_place.dart` (`lib/features/map/component/place/sheet_place.dart`)
   route/
      <!-- ルート -->
      - [x] sheet_route.dart (`lib/features/map/component/route/sheet_route.dart`)
      <!-- card_route_processをリスト表示 -->
      - [x] section_route_process.dart (`lib/features/map/component/route/section_route_process.dart`)
      - [x] card_route_process.dart (`lib/features/map/component/route/card_route_process.dart`)
   navigation/
      - [ ] (未着手)
   <!-- ローディングUI -->
   - [x] map_loading.dart (`lib/features/map/component/map_loading.dart`)
- class/
   - [x] class_latlang.dart (`lib/features/map/class/class_latlang.dart`)
   class LatLng {
      - [x] <double> latitude;
      - [x] <double> longitude;
      <!-- Mapbox 用 [lng, lat] リストが必要なら -->
      - [x] List<double> toMapboxList() => [longitude, latitude];
   }
- operation/
   <!-- 初期化（権限、現在地、Puck） -->
   - [x] map_initializer.dart (`lib/features/map/operation/map_initializer.dart`)
   <!-- カメラ移動・パディング調整 -->
   - [x] map_camera.dart (`lib/features/map/operation/map_camera.dart`)
   <!-- ピンの追加・削除・選択 -->
   - [x] map_pin.dart (`lib/features/map/operation/map_pin.dart`)
   - [x] map_place_query.dart (`lib/features/map/operation/map_place_query.dart`)
   - [x] map_pin_animation.dart (`lib/features/map/operation/map_pin_animation.dart`)
   - [x] supabase/table_places.dart (`lib/features/map/operation/supabase/table_places.dart`)

## Agent ファイル
<!-- Agentのメイン -->
- [x] sheet_agent.dart -> `sheet_agent_chat.dart` (`lib/features/agent/sheet_agent_chat.dart`)
- component/
   - [x] chat_bubble.dart (`lib/features/agent/component/chat_agent_content/chat_bubble.dart`)
   <!-- chat_bubbleとinput_areaで使用する -->
   - [x] page_image_preview.dart (`lib/features/agent/component/input_area/image/page_image_preview.dart`)
   <!-- 生成される内容が多機能になることを予想し、フォルダにした -->
   - chat_agent_content/
      - [x] chat_agent_content.dart 相当: `agent_chat_list.dart` (`lib/features/agent/component/chat_agent_content/agent_chat_list.dart`)
      - [x] thinking_process_view.dart (`lib/features/agent/component/chat_agent_content/thinking_process_view.dart`) <!-- AIの「思考ステップ」を可視化するUI -->
   - sidebar/
      <!-- チャットを日時順で表示、pinを留めれる。 -->
      <!--ゴミ箱あり。30日保存。-->
      - [x] agent_chat_history_list.dart 相当: `agent_chat_history.dart` (`lib/features/agent/component/sidebar/agent_chat_history.dart`)
      - [x] overlay_agent_search_results.dart 相当: `search_agent_chat_history.dart` (`lib/features/agent/component/sidebar/search_agent_chat_history.dart`)
      - [x] agent_chat_tile.dart (`lib/features/agent/component/sidebar/agent_chat_tile.dart`)
      - [x] agent_chat_sidebar.dart (`lib/features/agent/component/sidebar/agent_chat_sidebar.dart`)
   - agent_input_area/
      <!-- 入力UIは shared/components/input_area/ の InputArea を使用。 -->
      <!-- page_image_preview.dartで、画像に説明を加える際も使う -->
      - [x] sheet_agent_input_config.dart (`lib/features/agent/component/input_area/sheet_agent_input_config.dart`)
      - [x] input_area.dart (`lib/features/agent/component/input_area/input_area.dart`)
- class/
   - [x] class_agent_chat.dart (`lib/features/agent/class/class_agent_chat.dart`)
   class AgentChat {
      - [x] <String> id;
      - [x] <String> title;
      - [x] <bool> pin;
      - [x] <String?> summary;
      - [x] List<AgentMessage> messages;
      <!-- ロジックは agent_chat/ 配下の Service クラスへ集約 -->
   }
   - [x] class_agent_message.dart (`lib/features/agent/class/class_agent_message.dart`)
   class AgentMessage {
      - [x] <String> id;
      - [x] <String> userId;
      <!-- ユーザーがTextFieldに入力をした時点でmessageを更新 -->
      - [x] <String> message;
      - [x] List<MultiImageFile> imageFiles;
      - [x] <String?> response;
      - [x] <DateTime> sendAt;
   }
   <!-- RAG用のベクトル化されたメッセージ -->
   <!-- inputAnalyzerで生成されたメッセージをベクトル化-->
   - [x] class_agent_message_vector.dart (`lib/features/agent/class/class_agent_message_vector.dart`)
   class AgentMessageVector {
      - [x] <String> messageId;
      <!-- InputAnalyzerの結果とそのベクトル化 -->
      - [x] <String> summary;
      - [x] List<double> vector;
      - [x] <DateTime> sendAt;
      <!-- extractedArea / location (String または Geo) / extractedCategories (List\<String\>) / hasImage (bool) / extractedKeywords (List\<String\>) // フィルタリング用メタデータ -->
      - [x] Map<String, dynamic> metadata;
   }

- operation/
   - agent_chat/
      <!-- 初期化：保存された履歴データ等を取得 -->
      - [x] agent_chat_initializer.dart 相当: `init_agent_chat.dart` (`lib/features/agent/init_agent_chat.dart`)

      <!-- ファサード：チャット機能の全体制御 (Coordinator) -->
      - [x] agent_chat_coordinator.dart (`lib/features/agent/operation/agent_chat_coordinator.dart`)
      class AgentChatCoordinator	 {
         <!-- 役割: ユーザー入力(Text/Image)を受け取り、以下のフローを制御する -->
         <!-- 処理フロー: 1.Analyzer -> 2.Executor -> 3.Composer -> 4.PostProcess -->
         - [x] Stream<AgentMessage> sendMessage(String text, List<MultiImageFile> images);
      }

      <!-- ステップ①：入力解析と計画 (Brain) -->
      - [x] agent_input_analyzer.dart (`lib/features/agent/operation/agent_input_analyzer.dart`)
      class AgentInputAnalyzer {
         <!-- 役割: Gemini 1.5 Flash を使用し、ユーザーの意図を理解・実行計画(JSON)を策定 -->
         <!-- 入力: ユーザー発言, 画像, 直近会話履歴, UserPreference(Static+Summary) -->
         <!-- 出力: ToolCalls(実行すべきツールリスト), MemoryUpdate(抽出された新たな好み・事実) -->
         - [x] Future<AnalysisResult> analyze(InputContext context);
      }

      <!-- ステップ②：ツール実行 (Hands) -->
      - [x] agent_tool_executor.dart (`lib/features/agent/operation/agent_tool_executor.dart`)
      class AgentToolExecutor {
         <!-- 役割: Analyzerが提案したツールを並列実行し、具体的なデータを収集する -->
         <!-- 処理: RAG(好み検索) -> 外部API(Mapbox/GooglePlaces) -> Re-ranking(統合スコアリング) -->
         - [x] Future<List<ToolResult>> execute(List<ToolCall> calls);
      }

      <!-- ステップ③：最終回答生成 (Mouth) -->
      - [x] agent_response_composer.dart (`lib/features/agent/operation/agent_response_composer.dart`)
      class AgentResponseComposer {
         <!-- 役割: ツール実行結果と当初の計画を元に、ユーザーへの最終回答を作成する -->
         <!-- 処理: 検索結果の要約、ユーザーへの語りかけ、UI表示用データ(Mapマーカー等)の整形 -->
         - [x] Future<AgentMessage> compose(AnalysisResult plan, List<ToolResult> results);
      }

      <!-- ステップ④：事後処理 (Background) -->
      - [x] agent_post_processor.dart (`lib/features/agent/operation/agent_post_processor.dart`)
      class AgentPostProcessor {
         <!-- 役割: レスポンス返却後の非同期処理（ユーザーを待たせない） -->
         <!-- 処理: MemoryUpdateのDB保存, 会話ログのベクトル化追加, プロファイル要約の定期更新 -->
         - [x] Future<void> run(MemoryUpdate update, AgentMessage message);
      }
      
   - generate_ai/
      - helper/
         <!-- Function Callingについてまとめたデータ inputAnalyzerで使用 -->
         <!-- AIが理解できる形式（JSON Schemaなど） -->
         - [x] agent_toold.dart -> `agent_tool.dart` (`lib/features/agent/operation/generate_ai/helper/agent_tool.dart`)
         class AgentTools{

         }
         - [x] estimate_token_count.dart (`lib/features/agent/operation/generate_ai/helper/estimate_token_count.dart`)
            - estimateTokenCount(string model) {
               <!-- モデルによってswitch文で切り替える -->
            };
      - gemini/
         - [x] models_gemini.dart (`lib/features/agent/operation/generate_ai/gemini/models_gemini.dart`)
         - [x] generate_by_gemini.dart (`lib/features/agent/operation/generate_ai/gemini/generate_by_gemini.dart`)
            - [x] Future<GenerateContentResponse> geminiGenerateContent (){}
            - [x] Stream<GenerateContentResponse> geminiGenerateContentStream (){}
      - gpt/
         - [ ] models_gpt.dart
         - [ ] generate_by_gpt.dart
            - [ ] Future<ChatCompletion> gptGenerateContent (){}
            - [ ] Stream<ChatCompletionChunk> gptGenerateContentStream (){}
- [x] state_agent.dart (`lib/features/agent/state_agent.dart`) <!-- Agent関連の定数・providerを格納 -->
   <!-- ユーザーが利用するたびに変わっていく -->
  - [ ] <String> system_prompt;

- [x] page_agent_chat.dart 相当: `sheet_agent_chat.dart` (`lib/features/agent/sheet_agent_chat.dart`) <!-- 中心となるファイル -->

