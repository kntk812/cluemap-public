// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Cluemap';

  @override
  String get hello => 'こんにちは';

  @override
  String get searchHint => '場所を検索...';

  @override
  String get settings => '設定';

  @override
  String get dm_list_title => 'メッセージ';

  @override
  String get chat_conversation_title => '会話';

  @override
  String get chat_sample_conversation_title => 'サンプル会話';

  @override
  String get chat_list_empty_title => 'まだメッセージがありません';

  @override
  String get chat_list_empty_body => '会話はここに表示されます。';

  @override
  String get chat_list_load_error => '会話を読み込めませんでした。';

  @override
  String get chat_sync_failed_showing_cached => '同期に失敗したため、保存済みデータを表示しています。';

  @override
  String get chat_list_retry => '再試行';

  @override
  String get chat_group_default_name => 'グループ';

  @override
  String chat_group_title_with_count(String name, int count) {
    return '$name（$count）';
  }

  @override
  String get chat_dm_peer_unknown => 'ユーザー';

  @override
  String get chat_message_hint => 'メッセージ';

  @override
  String get chat_messages_empty => 'まだメッセージがありません';

  @override
  String get chat_messages_load_error => 'メッセージを読み込めませんでした。';

  @override
  String get chat_send_failed => '送信できませんでした。';

  @override
  String get chat_send => '送信';

  @override
  String get chat_tab_talk => 'トーク';

  @override
  String get chat_tab_posts => '投稿';

  @override
  String get chat_posts_placeholder => '投稿はここに表示されます。';

  @override
  String get chat_group_no_channels => 'このグループにチャンネルがありません。';

  @override
  String get chat_folder_uncategorized => '未分類';

  @override
  String get chat_folder_empty => 'このフォルダは空です。';

  @override
  String get chat_channels_load_error => 'チャンネルを読み込めませんでした。';

  @override
  String get chat_thread_title => 'CLUEMAP • 返信';

  @override
  String get chat_thread_root_not_found => 'メッセージが見つかりませんでした。';

  @override
  String chat_thread_reply_count(int count) {
    return '$count件の返信';
  }

  @override
  String chat_read_count(int count) {
    return '既読$count';
  }

  @override
  String get chat_read => '既読';

  @override
  String get chat_quote_deleted => '引用元メッセージは利用できません。';

  @override
  String get chat_quote_replying_to => '引用して返信中';

  @override
  String get chat_app_bar_search_messages => '表示中のメッセージを検索';

  @override
  String get chat_app_bar_add_participants => '新しいチャット';

  @override
  String get chat_add_menu_create_dm => 'DMを作成';

  @override
  String get chat_add_menu_create_group => 'グループチャットを作成';

  @override
  String get chat_add_menu_create_folder => 'フォルダを作成';

  @override
  String get chat_folder_create_title => 'フォルダを作成';

  @override
  String get chat_folder_create_hint => 'フォルダ名';

  @override
  String get chat_folder_create_submit => '作成';

  @override
  String get chat_folder_create_error => 'フォルダを作成できませんでした。';

  @override
  String get chat_folder_more_actions => 'フォルダ操作';

  @override
  String chat_folder_delete_confirm(String name) {
    return '「$name」を削除してよろしいですか？';
  }

  @override
  String get chat_folder_delete_submit => '削除';

  @override
  String get chat_folder_delete_error => 'フォルダを削除できませんでした。';

  @override
  String get dm_folder_item_subtitle => 'このフォルダを開くと、チャット一覧が表示されます。';

  @override
  String dm_folder_item_count(int count) {
    return '$count件のチャット';
  }

  @override
  String get chat_add_users_title => '新しいチャット';

  @override
  String get chat_add_users_search_hint => '名前またはユーザー名で検索';

  @override
  String get chat_add_users_create => '作成';

  @override
  String get chat_add_users_empty => '表示できるユーザーがいません。';

  @override
  String get chat_add_users_load_error => 'ユーザーを読み込めませんでした。';

  @override
  String get chat_add_users_create_error => 'チャットを作成できませんでした。';

  @override
  String get chat_messages_filter_sheet_title => 'メッセージを絞り込み';

  @override
  String get chat_messages_filter_clear => 'クリア';

  @override
  String get chat_messages_filter_done => '完了';

  @override
  String get chat_messages_no_search_results => '一致するメッセージがありません。';

  @override
  String get welcome_title => 'くるーまっぷ';

  @override
  String get welcome_message => 'あなただけの新しい旅へようこそ。';

  @override
  String get welcome_start => 'はじめる';

  @override
  String get auth_pleaseAuthenticate => '認証を行ってください';

  @override
  String get auth_phoneNumber => '電話番号';

  @override
  String get auth_errorInvalidPhoneNumber => '半角数字で電話番号を入力してください';

  @override
  String get auth_errorPhoneNumberLength => '電話番号の桁数が正しくありません。';

  @override
  String get auth_errorCorrectPhoneNumber => '正しい電話番号を入力してください';

  @override
  String get auth_errorSending => '送信中にエラーが発生しました。';

  @override
  String get auth_errorTerms => '利用規約を開けませんでした。';

  @override
  String get auth_errorPrivacy => 'プライバシーポリシーを開けませんでした。';

  @override
  String get auth_errorCommunityGuidelines => 'コミュニティガイドラインを開けませんでした。';

  @override
  String get auth_termsListFinalSeparator => '、および';

  @override
  String get auth_communityGuidelinesLink => 'コミュニティガイドライン';

  @override
  String get auth_termsPrefix => 'この操作を行うと、Cluemapの';

  @override
  String get auth_termsLink => '利用規約';

  @override
  String get auth_privacyLink => 'プライバシーポリシー';

  @override
  String get auth_termsSuffix => 'に同意したものとみなします。';

  @override
  String get auth_sendCode => '認証メッセージを送信';

  @override
  String get auth_enterCode => 'コードを入力';

  @override
  String get auth_enterCodeDesc => 'SMSで届いた6桁の認証コードを入力してください';

  @override
  String get auth_errorInvalidCode => '半角数字で認証コードを入力してください';

  @override
  String get auth_resendError => '再送信中にエラーが発生しました。';

  @override
  String get auth_resendSuccess => '認証コードを再送信しました';

  @override
  String get auth_resendButton => 'コードを再送信';

  @override
  String get auth_next => '次へ';

  @override
  String get auth_createUser_complete => '完成';

  @override
  String get auth_createUser_finalizeError => 'プロフィールを保存できませんでした。もう一度お試しください。';

  @override
  String get auth_createUser_profileRefreshError =>
      '保存は完了しましたが、情報を更新できませんでした。もう一度お試しください。';

  @override
  String get auth_createUser_saving => '保存中…';

  @override
  String get auth_createUser_avatarUploadFailed =>
      'プロフィール写真をアップロードできませんでした。写真なしで登録を完了しました。';

  @override
  String get auth_createUser_avatarSourceCamera => 'カメラ';

  @override
  String get auth_createUser_avatarSourceGallery => 'フォトライブラリ';

  @override
  String get auth_createUser_cropTitle => '写真を調整';

  @override
  String get auth_selectCountry => '国/地域を選択';

  @override
  String get auth_searchCountry => '国名、コードを検索';

  @override
  String get auth_createUser_step1_title => '名前を教えてください';

  @override
  String get auth_createUser_nameLabel => '名前';

  @override
  String get auth_createUser_nameHint => 'プロフィールに表示する名前';

  @override
  String get auth_createUser_errorNameEmpty => '名前を入力してください';

  @override
  String auth_createUser_errorNameTooLong(int max) {
    return '名前は$max文字以内で入力してください';
  }

  @override
  String get auth_createUser_step2_title => '生年月日を入力してください';

  @override
  String get auth_createUser_step2_subtitle => '年齢に応じた体験のために利用します。';

  @override
  String get auth_createUser_birthdateLabel => '誕生日';

  @override
  String get auth_createUser_birthdateHint => '誕生日を選択';

  @override
  String get auth_createUser_birthdateSelect => '日付を選択';

  @override
  String get auth_createUser_birthdateLockedNotice => 'プロフィール完成後は変更できません。';

  @override
  String get auth_createUser_birthdatePickerDone => '完了';

  @override
  String get auth_createUser_birthdatePickerCancel => 'キャンセル';

  @override
  String auth_createUser_birthdateAgeConfirm(int age) {
    return '私は$age歳です。';
  }

  @override
  String get auth_createUser_errorBirthdateEmpty => '誕生日を選択してください';

  @override
  String get auth_createUser_errorBirthdateInFuture => '未来の日付は選択できません';

  @override
  String get auth_createUser_errorBirthdateTooYoung => '12歳以下はご利用できません';

  @override
  String auth_createUser_errorBirthdateTooOld(int maxAge) {
    return '$maxAge歳以下の誕生日を選択してください';
  }

  @override
  String get auth_createUser_step3_title => 'プロフィール画像を設定（任意）';

  @override
  String get auth_createUser_photoHint => 'あとで変更できます';

  @override
  String get auth_createUser_photoSelect => '写真を選択';

  @override
  String get auth_createUser_photoChange => '写真を変更';

  @override
  String get auth_createUser_photoRemove => '写真を削除';

  @override
  String get auth_skip => 'スキップ';

  @override
  String get home_searchPlaceholder => 'どんな場所に行きたい？';

  @override
  String get home_sheetPoc_openSheetB => 'シートBを開く';

  @override
  String get home_sheetPoc_back => '戻る';

  @override
  String get nav_home => 'ホーム';

  @override
  String get nav_explorer => '探索';

  @override
  String get nav_add => '作成';

  @override
  String get nav_mail => 'メール';

  @override
  String get nav_calendar => 'カレンダー';

  @override
  String get nav_talk => 'トーク';

  @override
  String get nav_plan => 'プラン';

  @override
  String get nav_account => 'アカウント';

  @override
  String get account_loading => 'アカウント (読込中)';

  @override
  String get account_title => 'アカウント';

  @override
  String get account_logout => 'ログアウト';

  @override
  String get account_delete => 'アカウント削除';

  @override
  String get account_deleteConfirm => '本当にアカウントを削除しますか？\nこの操作は取り消せません。';

  @override
  String get account_cancel => 'キャンセル';

  @override
  String get account_confirmDelete => '削除する';

  @override
  String account_errorDelete(String error) {
    return 'アカウントの削除に失敗しました: $error';
  }

  @override
  String get account_settings_title => 'アカウント設定';

  @override
  String get account_settings_language => '言語';

  @override
  String get account_settings_languageEnglish => 'English';

  @override
  String get account_settings_languageJapanese => '日本語';

  @override
  String get account_settings_sectionAccount => 'アカウント';

  @override
  String get account_settings_sectionLegal => '規約とポリシー';

  @override
  String get account_profile_tabPosts => '投稿';

  @override
  String get account_profile_tabProfile => 'プロフィール';

  @override
  String get account_posts_emptyTitle => '写真付きの投稿はありません';

  @override
  String get account_posts_emptyBody => '画像のある投稿がここに表示されます。';

  @override
  String get account_profile_dataEmpty => '表示できるプロフィール情報がありません';

  @override
  String get account_profile_loadError => 'プロフィールを読み込めませんでした。';

  @override
  String get account_profile_statPosts => '投稿';

  @override
  String get account_profile_statMeets => 'ミート';

  @override
  String get account_profile_statFollowers => 'フォロワー';

  @override
  String get account_profile_avatarRemove => 'プロフィール画像を削除';

  @override
  String get account_profile_avatarRemoveDialogBody => '現在のプロフィール画像を削除します。';

  @override
  String get account_profile_avatarUpdateFailed => 'プロフィール写真を更新できませんでした。';

  @override
  String get account_posts_layoutList => 'リスト';

  @override
  String get account_posts_layoutGrid => 'グリッド';

  @override
  String get account_posts_showAsList => 'リスト表示に切り替え';

  @override
  String get account_posts_showAsGrid => 'グリッド表示に切り替え';

  @override
  String get location_custom => '指定位置';

  @override
  String get location_category => '場所';

  @override
  String get location_route => 'ルート';

  @override
  String get location_post => '投稿';

  @override
  String get location_search => '検索';

  @override
  String get map_placeResolveFailed => '場所の座標を取得できませんでした。別の候補を試してください。';

  @override
  String get route_car => '車';

  @override
  String get route_walk => '徒歩';

  @override
  String get route_bike => '自転車';

  @override
  String get route_transit => '公共交通';

  @override
  String get route_startNavi => 'ナビ開始';

  @override
  String get route_waypointOrigin => '出発地';

  @override
  String get route_naviStartFailed => 'ナビを開始できませんでした。';

  @override
  String get route_naviRequiresFullRebuild =>
      'アプリを完全に終了してから再度実行してください。ホットリスタートではナビ機能が読み込まれません。';

  @override
  String get route_via => '経由地';

  @override
  String get route_directions => '道順';

  @override
  String get location_permission_modal_title => '地図でいまの場所を表示';

  @override
  String get location_permission_modal_body =>
      'いまいる場所を地図上に示し、そこからルートを検索できます。Cluemap があなたの旅に寄り添うために、位置情報の許可をお願いします。';

  @override
  String get location_permission_modal_allowButton => '位置情報を許可する';

  @override
  String get location_permission_modal_dontShowAgain => '次回から表示しない';

  @override
  String get offline_modal_title => '現在オフラインです';

  @override
  String get offline_modal_body =>
      '地図やスポットの最新情報を読み込むにはネットワーク接続が必要です。接続を確認してからもう一度お試しください。';

  @override
  String get offline_modal_okButton => 'OK';

  @override
  String get route_locationPermissionDenied => 'ルート表示には位置情報の許可が必要です。';

  @override
  String get route_locationPermissionPermanentlyDenied =>
      '位置情報がオフです。設定から許可してください。';

  @override
  String get route_locationServiceDisabled =>
      '端末の位置情報サービスがオフです。オンにするとルートを表示できます。';

  @override
  String get route_locationUnavailable => '現在地を取得できませんでした。もう一度お試しください。';

  @override
  String get route_openSettings => '設定';

  @override
  String get route_stepEmpty => '—';

  @override
  String get route_loadFailed => 'ルートを読み込めませんでした。';

  @override
  String get route_retry => '再試行';

  @override
  String get route_tryAnotherMode => '別の手段で試す';

  @override
  String get route_openInExternalMaps => '地図アプリで開く';

  @override
  String get route_transitNotConfigured => 'この環境では公共交通のルートを利用できません。';

  @override
  String route_durationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String route_durationHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String route_distanceKilometers(String km) {
    return '$km km';
  }

  @override
  String route_distanceMeters(int m) {
    return '$m m';
  }

  @override
  String get image_preview => '画像プレビュー';

  @override
  String get image_addDescription => '説明を追加（任意）';

  @override
  String get image_flashNotSupported => 'このカメラはフラッシュに対応していない可能性があります';

  @override
  String image_errorCapture(String error) {
    return '撮影エラー: $error';
  }

  @override
  String get agent_camera => 'カメラ';

  @override
  String get agent_gallery => 'ギャラリー';

  @override
  String get agent_newChat => '新しいチャット';

  @override
  String get agent_thinkingSteps => '思考ステップ';

  @override
  String get agent_error_general => 'エラーが発生しました。';

  @override
  String get common_inputPlaceholder => 'メッセージを入力...';

  @override
  String get common_comingSoon => '準備中...';

  @override
  String get common_separator => '、';

  @override
  String get location_unknown => '不明な場所';

  @override
  String get agent_error_network => '通信エラーが発生しました。';

  @override
  String get auth_createUser_step4_title => 'Cluemapを利用する目的は何ですか？';

  @override
  String get auth_createUser_step4_instruction => '該当するものをすべて選択してください';

  @override
  String get auth_createUser_step4_option_travelCompanions => '旅仲間を探したい';

  @override
  String get auth_createUser_step4_option_playmates => '一緒に遊べる人を見つけたい';

  @override
  String get auth_createUser_step4_option_killTime => '暇つぶし';

  @override
  String get auth_createUser_step4_option_romance => '恋愛の出会いも見つけたい';

  @override
  String get auth_createUser_step4_option_travelJournal => '旅の記録を残したい';

  @override
  String get auth_createUser_step4_option_spotSearch => 'スポットの検索をしたい';

  @override
  String get auth_createUser_step4_option_browseApp => 'とりあえずアプリを見てみたい';

  @override
  String get auth_createUser_step5_title => 'もうひとつ';

  @override
  String get auth_createUser_step5_question => '今回の旅で重視したいことは？';

  @override
  String get auth_createUser_step5_option_relax => 'のんびり';

  @override
  String get auth_createUser_step5_option_eat => 'グルメ';

  @override
  String get auth_createUser_step5_option_discover => '発見';

  @override
  String get post_card_authorUnknown => '不明なユーザー';

  @override
  String get post_author_openProfile => 'プロフィールを表示';

  @override
  String get post_delete_confirm_title => '投稿を削除';

  @override
  String get post_delete_confirm_body => 'この投稿を削除してよろしいですか？';

  @override
  String get post_delete_confirm_action => '削除';

  @override
  String get post_delete_success => '投稿を削除しました';

  @override
  String get post_delete_error => '投稿を削除できませんでした。';

  @override
  String get calendar_day_today => '今日';

  @override
  String get calendar_day_tomorrow => '明日';

  @override
  String get calendar_header_search => '検索';

  @override
  String get calendar_header_add => '追加';

  @override
  String get calendar_coming_soon => '準備中';

  @override
  String get calendar_posts_loadError => '読み込みに失敗しました';

  @override
  String get calendar_posts_empty_hint => '投稿がありません';
}
