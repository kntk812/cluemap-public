import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja')
  ];

  /// No description provided for @appTitle.
  ///
  /// In ja, this message translates to:
  /// **'Cluemap'**
  String get appTitle;

  /// 挨拶のメッセージ
  ///
  /// In ja, this message translates to:
  /// **'こんにちは'**
  String get hello;

  /// No description provided for @searchHint.
  ///
  /// In ja, this message translates to:
  /// **'場所を検索...'**
  String get searchHint;

  /// No description provided for @settings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settings;

  /// No description provided for @dm_list_title.
  ///
  /// In ja, this message translates to:
  /// **'メッセージ'**
  String get dm_list_title;

  /// No description provided for @chat_conversation_title.
  ///
  /// In ja, this message translates to:
  /// **'会話'**
  String get chat_conversation_title;

  /// No description provided for @chat_sample_conversation_title.
  ///
  /// In ja, this message translates to:
  /// **'サンプル会話'**
  String get chat_sample_conversation_title;

  /// No description provided for @chat_list_empty_title.
  ///
  /// In ja, this message translates to:
  /// **'まだメッセージがありません'**
  String get chat_list_empty_title;

  /// No description provided for @chat_list_empty_body.
  ///
  /// In ja, this message translates to:
  /// **'会話はここに表示されます。'**
  String get chat_list_empty_body;

  /// No description provided for @chat_list_load_error.
  ///
  /// In ja, this message translates to:
  /// **'会話を読み込めませんでした。'**
  String get chat_list_load_error;

  /// No description provided for @chat_sync_failed_showing_cached.
  ///
  /// In ja, this message translates to:
  /// **'同期に失敗したため、保存済みデータを表示しています。'**
  String get chat_sync_failed_showing_cached;

  /// No description provided for @chat_list_retry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get chat_list_retry;

  /// No description provided for @chat_group_default_name.
  ///
  /// In ja, this message translates to:
  /// **'グループ'**
  String get chat_group_default_name;

  /// No description provided for @chat_group_title_with_count.
  ///
  /// In ja, this message translates to:
  /// **'{name}（{count}）'**
  String chat_group_title_with_count(String name, int count);

  /// No description provided for @chat_dm_peer_unknown.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー'**
  String get chat_dm_peer_unknown;

  /// No description provided for @chat_message_hint.
  ///
  /// In ja, this message translates to:
  /// **'メッセージ'**
  String get chat_message_hint;

  /// No description provided for @chat_messages_empty.
  ///
  /// In ja, this message translates to:
  /// **'まだメッセージがありません'**
  String get chat_messages_empty;

  /// No description provided for @chat_messages_load_error.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを読み込めませんでした。'**
  String get chat_messages_load_error;

  /// No description provided for @chat_send_failed.
  ///
  /// In ja, this message translates to:
  /// **'送信できませんでした。'**
  String get chat_send_failed;

  /// No description provided for @chat_send.
  ///
  /// In ja, this message translates to:
  /// **'送信'**
  String get chat_send;

  /// No description provided for @chat_tab_talk.
  ///
  /// In ja, this message translates to:
  /// **'トーク'**
  String get chat_tab_talk;

  /// No description provided for @chat_tab_posts.
  ///
  /// In ja, this message translates to:
  /// **'投稿'**
  String get chat_tab_posts;

  /// No description provided for @chat_posts_placeholder.
  ///
  /// In ja, this message translates to:
  /// **'投稿はここに表示されます。'**
  String get chat_posts_placeholder;

  /// No description provided for @chat_group_no_channels.
  ///
  /// In ja, this message translates to:
  /// **'このグループにチャンネルがありません。'**
  String get chat_group_no_channels;

  /// No description provided for @chat_folder_uncategorized.
  ///
  /// In ja, this message translates to:
  /// **'未分類'**
  String get chat_folder_uncategorized;

  /// No description provided for @chat_folder_empty.
  ///
  /// In ja, this message translates to:
  /// **'このフォルダは空です。'**
  String get chat_folder_empty;

  /// No description provided for @chat_channels_load_error.
  ///
  /// In ja, this message translates to:
  /// **'チャンネルを読み込めませんでした。'**
  String get chat_channels_load_error;

  /// No description provided for @chat_thread_title.
  ///
  /// In ja, this message translates to:
  /// **'CLUEMAP • 返信'**
  String get chat_thread_title;

  /// No description provided for @chat_thread_root_not_found.
  ///
  /// In ja, this message translates to:
  /// **'メッセージが見つかりませんでした。'**
  String get chat_thread_root_not_found;

  /// No description provided for @chat_thread_reply_count.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の返信'**
  String chat_thread_reply_count(int count);

  /// No description provided for @chat_read_count.
  ///
  /// In ja, this message translates to:
  /// **'既読{count}'**
  String chat_read_count(int count);

  /// No description provided for @chat_read.
  ///
  /// In ja, this message translates to:
  /// **'既読'**
  String get chat_read;

  /// No description provided for @chat_quote_deleted.
  ///
  /// In ja, this message translates to:
  /// **'引用元メッセージは利用できません。'**
  String get chat_quote_deleted;

  /// No description provided for @chat_quote_replying_to.
  ///
  /// In ja, this message translates to:
  /// **'引用して返信中'**
  String get chat_quote_replying_to;

  /// No description provided for @chat_app_bar_search_messages.
  ///
  /// In ja, this message translates to:
  /// **'表示中のメッセージを検索'**
  String get chat_app_bar_search_messages;

  /// No description provided for @chat_app_bar_add_participants.
  ///
  /// In ja, this message translates to:
  /// **'新しいチャット'**
  String get chat_app_bar_add_participants;

  /// No description provided for @chat_add_menu_create_dm.
  ///
  /// In ja, this message translates to:
  /// **'DMを作成'**
  String get chat_add_menu_create_dm;

  /// No description provided for @chat_add_menu_create_group.
  ///
  /// In ja, this message translates to:
  /// **'グループチャットを作成'**
  String get chat_add_menu_create_group;

  /// No description provided for @chat_add_menu_create_folder.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを作成'**
  String get chat_add_menu_create_folder;

  /// No description provided for @chat_folder_create_title.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを作成'**
  String get chat_folder_create_title;

  /// No description provided for @chat_folder_create_hint.
  ///
  /// In ja, this message translates to:
  /// **'フォルダ名'**
  String get chat_folder_create_hint;

  /// No description provided for @chat_folder_create_submit.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get chat_folder_create_submit;

  /// No description provided for @chat_folder_create_error.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを作成できませんでした。'**
  String get chat_folder_create_error;

  /// No description provided for @chat_folder_more_actions.
  ///
  /// In ja, this message translates to:
  /// **'フォルダ操作'**
  String get chat_folder_more_actions;

  /// No description provided for @chat_folder_delete_confirm.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を削除してよろしいですか？'**
  String chat_folder_delete_confirm(String name);

  /// No description provided for @chat_folder_delete_submit.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get chat_folder_delete_submit;

  /// No description provided for @chat_folder_delete_error.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを削除できませんでした。'**
  String get chat_folder_delete_error;

  /// No description provided for @dm_folder_item_subtitle.
  ///
  /// In ja, this message translates to:
  /// **'このフォルダを開くと、チャット一覧が表示されます。'**
  String get dm_folder_item_subtitle;

  /// No description provided for @dm_folder_item_count.
  ///
  /// In ja, this message translates to:
  /// **'{count}件のチャット'**
  String dm_folder_item_count(int count);

  /// No description provided for @chat_add_users_title.
  ///
  /// In ja, this message translates to:
  /// **'新しいチャット'**
  String get chat_add_users_title;

  /// No description provided for @chat_add_users_search_hint.
  ///
  /// In ja, this message translates to:
  /// **'名前またはユーザー名で検索'**
  String get chat_add_users_search_hint;

  /// No description provided for @chat_add_users_create.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get chat_add_users_create;

  /// No description provided for @chat_add_users_empty.
  ///
  /// In ja, this message translates to:
  /// **'表示できるユーザーがいません。'**
  String get chat_add_users_empty;

  /// No description provided for @chat_add_users_load_error.
  ///
  /// In ja, this message translates to:
  /// **'ユーザーを読み込めませんでした。'**
  String get chat_add_users_load_error;

  /// No description provided for @chat_add_users_create_error.
  ///
  /// In ja, this message translates to:
  /// **'チャットを作成できませんでした。'**
  String get chat_add_users_create_error;

  /// No description provided for @chat_messages_filter_sheet_title.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを絞り込み'**
  String get chat_messages_filter_sheet_title;

  /// No description provided for @chat_messages_filter_clear.
  ///
  /// In ja, this message translates to:
  /// **'クリア'**
  String get chat_messages_filter_clear;

  /// No description provided for @chat_messages_filter_done.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get chat_messages_filter_done;

  /// No description provided for @chat_messages_no_search_results.
  ///
  /// In ja, this message translates to:
  /// **'一致するメッセージがありません。'**
  String get chat_messages_no_search_results;

  /// No description provided for @welcome_title.
  ///
  /// In ja, this message translates to:
  /// **'くるーまっぷ'**
  String get welcome_title;

  /// No description provided for @welcome_message.
  ///
  /// In ja, this message translates to:
  /// **'あなただけの新しい旅へようこそ。'**
  String get welcome_message;

  /// No description provided for @welcome_start.
  ///
  /// In ja, this message translates to:
  /// **'はじめる'**
  String get welcome_start;

  /// No description provided for @auth_pleaseAuthenticate.
  ///
  /// In ja, this message translates to:
  /// **'認証を行ってください'**
  String get auth_pleaseAuthenticate;

  /// No description provided for @auth_phoneNumber.
  ///
  /// In ja, this message translates to:
  /// **'電話番号'**
  String get auth_phoneNumber;

  /// No description provided for @auth_errorInvalidPhoneNumber.
  ///
  /// In ja, this message translates to:
  /// **'半角数字で電話番号を入力してください'**
  String get auth_errorInvalidPhoneNumber;

  /// No description provided for @auth_errorPhoneNumberLength.
  ///
  /// In ja, this message translates to:
  /// **'電話番号の桁数が正しくありません。'**
  String get auth_errorPhoneNumberLength;

  /// No description provided for @auth_errorCorrectPhoneNumber.
  ///
  /// In ja, this message translates to:
  /// **'正しい電話番号を入力してください'**
  String get auth_errorCorrectPhoneNumber;

  /// No description provided for @auth_errorSending.
  ///
  /// In ja, this message translates to:
  /// **'送信中にエラーが発生しました。'**
  String get auth_errorSending;

  /// No description provided for @auth_errorTerms.
  ///
  /// In ja, this message translates to:
  /// **'利用規約を開けませんでした。'**
  String get auth_errorTerms;

  /// No description provided for @auth_errorPrivacy.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーポリシーを開けませんでした。'**
  String get auth_errorPrivacy;

  /// No description provided for @auth_errorCommunityGuidelines.
  ///
  /// In ja, this message translates to:
  /// **'コミュニティガイドラインを開けませんでした。'**
  String get auth_errorCommunityGuidelines;

  /// No description provided for @auth_termsListFinalSeparator.
  ///
  /// In ja, this message translates to:
  /// **'、および'**
  String get auth_termsListFinalSeparator;

  /// No description provided for @auth_communityGuidelinesLink.
  ///
  /// In ja, this message translates to:
  /// **'コミュニティガイドライン'**
  String get auth_communityGuidelinesLink;

  /// No description provided for @auth_termsPrefix.
  ///
  /// In ja, this message translates to:
  /// **'この操作を行うと、Cluemapの'**
  String get auth_termsPrefix;

  /// No description provided for @auth_termsLink.
  ///
  /// In ja, this message translates to:
  /// **'利用規約'**
  String get auth_termsLink;

  /// No description provided for @auth_privacyLink.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーポリシー'**
  String get auth_privacyLink;

  /// No description provided for @auth_termsSuffix.
  ///
  /// In ja, this message translates to:
  /// **'に同意したものとみなします。'**
  String get auth_termsSuffix;

  /// No description provided for @auth_sendCode.
  ///
  /// In ja, this message translates to:
  /// **'認証メッセージを送信'**
  String get auth_sendCode;

  /// No description provided for @auth_enterCode.
  ///
  /// In ja, this message translates to:
  /// **'コードを入力'**
  String get auth_enterCode;

  /// No description provided for @auth_enterCodeDesc.
  ///
  /// In ja, this message translates to:
  /// **'SMSで届いた6桁の認証コードを入力してください'**
  String get auth_enterCodeDesc;

  /// No description provided for @auth_errorInvalidCode.
  ///
  /// In ja, this message translates to:
  /// **'半角数字で認証コードを入力してください'**
  String get auth_errorInvalidCode;

  /// No description provided for @auth_resendError.
  ///
  /// In ja, this message translates to:
  /// **'再送信中にエラーが発生しました。'**
  String get auth_resendError;

  /// No description provided for @auth_resendSuccess.
  ///
  /// In ja, this message translates to:
  /// **'認証コードを再送信しました'**
  String get auth_resendSuccess;

  /// No description provided for @auth_resendButton.
  ///
  /// In ja, this message translates to:
  /// **'コードを再送信'**
  String get auth_resendButton;

  /// No description provided for @auth_next.
  ///
  /// In ja, this message translates to:
  /// **'次へ'**
  String get auth_next;

  /// No description provided for @auth_createUser_complete.
  ///
  /// In ja, this message translates to:
  /// **'完成'**
  String get auth_createUser_complete;

  /// No description provided for @auth_createUser_finalizeError.
  ///
  /// In ja, this message translates to:
  /// **'プロフィールを保存できませんでした。もう一度お試しください。'**
  String get auth_createUser_finalizeError;

  /// No description provided for @auth_createUser_profileRefreshError.
  ///
  /// In ja, this message translates to:
  /// **'保存は完了しましたが、情報を更新できませんでした。もう一度お試しください。'**
  String get auth_createUser_profileRefreshError;

  /// No description provided for @auth_createUser_saving.
  ///
  /// In ja, this message translates to:
  /// **'保存中…'**
  String get auth_createUser_saving;

  /// No description provided for @auth_createUser_avatarUploadFailed.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール写真をアップロードできませんでした。写真なしで登録を完了しました。'**
  String get auth_createUser_avatarUploadFailed;

  /// No description provided for @auth_createUser_avatarSourceCamera.
  ///
  /// In ja, this message translates to:
  /// **'カメラ'**
  String get auth_createUser_avatarSourceCamera;

  /// No description provided for @auth_createUser_avatarSourceGallery.
  ///
  /// In ja, this message translates to:
  /// **'フォトライブラリ'**
  String get auth_createUser_avatarSourceGallery;

  /// No description provided for @auth_createUser_cropTitle.
  ///
  /// In ja, this message translates to:
  /// **'写真を調整'**
  String get auth_createUser_cropTitle;

  /// No description provided for @auth_selectCountry.
  ///
  /// In ja, this message translates to:
  /// **'国/地域を選択'**
  String get auth_selectCountry;

  /// No description provided for @auth_searchCountry.
  ///
  /// In ja, this message translates to:
  /// **'国名、コードを検索'**
  String get auth_searchCountry;

  /// No description provided for @auth_createUser_step1_title.
  ///
  /// In ja, this message translates to:
  /// **'名前を教えてください'**
  String get auth_createUser_step1_title;

  /// No description provided for @auth_createUser_nameLabel.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get auth_createUser_nameLabel;

  /// No description provided for @auth_createUser_nameHint.
  ///
  /// In ja, this message translates to:
  /// **'プロフィールに表示する名前'**
  String get auth_createUser_nameHint;

  /// No description provided for @auth_createUser_errorNameEmpty.
  ///
  /// In ja, this message translates to:
  /// **'名前を入力してください'**
  String get auth_createUser_errorNameEmpty;

  /// No description provided for @auth_createUser_errorNameTooLong.
  ///
  /// In ja, this message translates to:
  /// **'名前は{max}文字以内で入力してください'**
  String auth_createUser_errorNameTooLong(int max);

  /// No description provided for @auth_createUser_step2_title.
  ///
  /// In ja, this message translates to:
  /// **'生年月日を入力してください'**
  String get auth_createUser_step2_title;

  /// No description provided for @auth_createUser_step2_subtitle.
  ///
  /// In ja, this message translates to:
  /// **'年齢に応じた体験のために利用します。'**
  String get auth_createUser_step2_subtitle;

  /// No description provided for @auth_createUser_birthdateLabel.
  ///
  /// In ja, this message translates to:
  /// **'誕生日'**
  String get auth_createUser_birthdateLabel;

  /// No description provided for @auth_createUser_birthdateHint.
  ///
  /// In ja, this message translates to:
  /// **'誕生日を選択'**
  String get auth_createUser_birthdateHint;

  /// No description provided for @auth_createUser_birthdateSelect.
  ///
  /// In ja, this message translates to:
  /// **'日付を選択'**
  String get auth_createUser_birthdateSelect;

  /// No description provided for @auth_createUser_birthdateLockedNotice.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール完成後は変更できません。'**
  String get auth_createUser_birthdateLockedNotice;

  /// No description provided for @auth_createUser_birthdatePickerDone.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get auth_createUser_birthdatePickerDone;

  /// No description provided for @auth_createUser_birthdatePickerCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get auth_createUser_birthdatePickerCancel;

  /// No description provided for @auth_createUser_birthdateAgeConfirm.
  ///
  /// In ja, this message translates to:
  /// **'私は{age}歳です。'**
  String auth_createUser_birthdateAgeConfirm(int age);

  /// No description provided for @auth_createUser_errorBirthdateEmpty.
  ///
  /// In ja, this message translates to:
  /// **'誕生日を選択してください'**
  String get auth_createUser_errorBirthdateEmpty;

  /// No description provided for @auth_createUser_errorBirthdateInFuture.
  ///
  /// In ja, this message translates to:
  /// **'未来の日付は選択できません'**
  String get auth_createUser_errorBirthdateInFuture;

  /// No description provided for @auth_createUser_errorBirthdateTooYoung.
  ///
  /// In ja, this message translates to:
  /// **'12歳以下はご利用できません'**
  String get auth_createUser_errorBirthdateTooYoung;

  /// No description provided for @auth_createUser_errorBirthdateTooOld.
  ///
  /// In ja, this message translates to:
  /// **'{maxAge}歳以下の誕生日を選択してください'**
  String auth_createUser_errorBirthdateTooOld(int maxAge);

  /// No description provided for @auth_createUser_step3_title.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール画像を設定（任意）'**
  String get auth_createUser_step3_title;

  /// No description provided for @auth_createUser_photoHint.
  ///
  /// In ja, this message translates to:
  /// **'あとで変更できます'**
  String get auth_createUser_photoHint;

  /// No description provided for @auth_createUser_photoSelect.
  ///
  /// In ja, this message translates to:
  /// **'写真を選択'**
  String get auth_createUser_photoSelect;

  /// No description provided for @auth_createUser_photoChange.
  ///
  /// In ja, this message translates to:
  /// **'写真を変更'**
  String get auth_createUser_photoChange;

  /// No description provided for @auth_createUser_photoRemove.
  ///
  /// In ja, this message translates to:
  /// **'写真を削除'**
  String get auth_createUser_photoRemove;

  /// No description provided for @auth_skip.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get auth_skip;

  /// No description provided for @home_searchPlaceholder.
  ///
  /// In ja, this message translates to:
  /// **'どんな場所に行きたい？'**
  String get home_searchPlaceholder;

  /// No description provided for @home_sheetPoc_openSheetB.
  ///
  /// In ja, this message translates to:
  /// **'シートBを開く'**
  String get home_sheetPoc_openSheetB;

  /// No description provided for @home_sheetPoc_back.
  ///
  /// In ja, this message translates to:
  /// **'戻る'**
  String get home_sheetPoc_back;

  /// No description provided for @nav_home.
  ///
  /// In ja, this message translates to:
  /// **'ホーム'**
  String get nav_home;

  /// No description provided for @nav_explorer.
  ///
  /// In ja, this message translates to:
  /// **'探索'**
  String get nav_explorer;

  /// No description provided for @nav_add.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get nav_add;

  /// No description provided for @nav_mail.
  ///
  /// In ja, this message translates to:
  /// **'メール'**
  String get nav_mail;

  /// No description provided for @nav_calendar.
  ///
  /// In ja, this message translates to:
  /// **'カレンダー'**
  String get nav_calendar;

  /// No description provided for @nav_talk.
  ///
  /// In ja, this message translates to:
  /// **'トーク'**
  String get nav_talk;

  /// No description provided for @nav_plan.
  ///
  /// In ja, this message translates to:
  /// **'プラン'**
  String get nav_plan;

  /// No description provided for @nav_account.
  ///
  /// In ja, this message translates to:
  /// **'アカウント'**
  String get nav_account;

  /// No description provided for @account_loading.
  ///
  /// In ja, this message translates to:
  /// **'アカウント (読込中)'**
  String get account_loading;

  /// No description provided for @account_title.
  ///
  /// In ja, this message translates to:
  /// **'アカウント'**
  String get account_title;

  /// No description provided for @account_logout.
  ///
  /// In ja, this message translates to:
  /// **'ログアウト'**
  String get account_logout;

  /// No description provided for @account_delete.
  ///
  /// In ja, this message translates to:
  /// **'アカウント削除'**
  String get account_delete;

  /// No description provided for @account_deleteConfirm.
  ///
  /// In ja, this message translates to:
  /// **'本当にアカウントを削除しますか？\nこの操作は取り消せません。'**
  String get account_deleteConfirm;

  /// No description provided for @account_cancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get account_cancel;

  /// No description provided for @account_confirmDelete.
  ///
  /// In ja, this message translates to:
  /// **'削除する'**
  String get account_confirmDelete;

  /// No description provided for @account_errorDelete.
  ///
  /// In ja, this message translates to:
  /// **'アカウントの削除に失敗しました: {error}'**
  String account_errorDelete(String error);

  /// No description provided for @account_settings_title.
  ///
  /// In ja, this message translates to:
  /// **'アカウント設定'**
  String get account_settings_title;

  /// No description provided for @account_settings_language.
  ///
  /// In ja, this message translates to:
  /// **'言語'**
  String get account_settings_language;

  /// No description provided for @account_settings_languageEnglish.
  ///
  /// In ja, this message translates to:
  /// **'English'**
  String get account_settings_languageEnglish;

  /// No description provided for @account_settings_languageJapanese.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get account_settings_languageJapanese;

  /// No description provided for @account_settings_sectionAccount.
  ///
  /// In ja, this message translates to:
  /// **'アカウント'**
  String get account_settings_sectionAccount;

  /// No description provided for @account_settings_sectionLegal.
  ///
  /// In ja, this message translates to:
  /// **'規約とポリシー'**
  String get account_settings_sectionLegal;

  /// No description provided for @account_profile_tabPosts.
  ///
  /// In ja, this message translates to:
  /// **'投稿'**
  String get account_profile_tabPosts;

  /// No description provided for @account_profile_tabProfile.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール'**
  String get account_profile_tabProfile;

  /// No description provided for @account_posts_emptyTitle.
  ///
  /// In ja, this message translates to:
  /// **'写真付きの投稿はありません'**
  String get account_posts_emptyTitle;

  /// No description provided for @account_posts_emptyBody.
  ///
  /// In ja, this message translates to:
  /// **'画像のある投稿がここに表示されます。'**
  String get account_posts_emptyBody;

  /// No description provided for @account_profile_dataEmpty.
  ///
  /// In ja, this message translates to:
  /// **'表示できるプロフィール情報がありません'**
  String get account_profile_dataEmpty;

  /// No description provided for @account_profile_loadError.
  ///
  /// In ja, this message translates to:
  /// **'プロフィールを読み込めませんでした。'**
  String get account_profile_loadError;

  /// No description provided for @account_profile_statPosts.
  ///
  /// In ja, this message translates to:
  /// **'投稿'**
  String get account_profile_statPosts;

  /// No description provided for @account_profile_statMeets.
  ///
  /// In ja, this message translates to:
  /// **'ミート'**
  String get account_profile_statMeets;

  /// No description provided for @account_profile_statFollowers.
  ///
  /// In ja, this message translates to:
  /// **'フォロワー'**
  String get account_profile_statFollowers;

  /// No description provided for @account_profile_avatarRemove.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール画像を削除'**
  String get account_profile_avatarRemove;

  /// No description provided for @account_profile_avatarRemoveDialogBody.
  ///
  /// In ja, this message translates to:
  /// **'現在のプロフィール画像を削除します。'**
  String get account_profile_avatarRemoveDialogBody;

  /// No description provided for @account_profile_avatarUpdateFailed.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール写真を更新できませんでした。'**
  String get account_profile_avatarUpdateFailed;

  /// No description provided for @account_posts_layoutList.
  ///
  /// In ja, this message translates to:
  /// **'リスト'**
  String get account_posts_layoutList;

  /// No description provided for @account_posts_layoutGrid.
  ///
  /// In ja, this message translates to:
  /// **'グリッド'**
  String get account_posts_layoutGrid;

  /// No description provided for @account_posts_showAsList.
  ///
  /// In ja, this message translates to:
  /// **'リスト表示に切り替え'**
  String get account_posts_showAsList;

  /// No description provided for @account_posts_showAsGrid.
  ///
  /// In ja, this message translates to:
  /// **'グリッド表示に切り替え'**
  String get account_posts_showAsGrid;

  /// No description provided for @location_custom.
  ///
  /// In ja, this message translates to:
  /// **'指定位置'**
  String get location_custom;

  /// No description provided for @location_category.
  ///
  /// In ja, this message translates to:
  /// **'場所'**
  String get location_category;

  /// No description provided for @location_route.
  ///
  /// In ja, this message translates to:
  /// **'ルート'**
  String get location_route;

  /// No description provided for @location_post.
  ///
  /// In ja, this message translates to:
  /// **'投稿'**
  String get location_post;

  /// No description provided for @location_search.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get location_search;

  /// No description provided for @map_placeResolveFailed.
  ///
  /// In ja, this message translates to:
  /// **'場所の座標を取得できませんでした。別の候補を試してください。'**
  String get map_placeResolveFailed;

  /// No description provided for @route_car.
  ///
  /// In ja, this message translates to:
  /// **'車'**
  String get route_car;

  /// No description provided for @route_walk.
  ///
  /// In ja, this message translates to:
  /// **'徒歩'**
  String get route_walk;

  /// No description provided for @route_bike.
  ///
  /// In ja, this message translates to:
  /// **'自転車'**
  String get route_bike;

  /// No description provided for @route_transit.
  ///
  /// In ja, this message translates to:
  /// **'公共交通'**
  String get route_transit;

  /// No description provided for @route_startNavi.
  ///
  /// In ja, this message translates to:
  /// **'ナビ開始'**
  String get route_startNavi;

  /// No description provided for @route_waypointOrigin.
  ///
  /// In ja, this message translates to:
  /// **'出発地'**
  String get route_waypointOrigin;

  /// No description provided for @route_naviStartFailed.
  ///
  /// In ja, this message translates to:
  /// **'ナビを開始できませんでした。'**
  String get route_naviStartFailed;

  /// No description provided for @route_naviRequiresFullRebuild.
  ///
  /// In ja, this message translates to:
  /// **'アプリを完全に終了してから再度実行してください。ホットリスタートではナビ機能が読み込まれません。'**
  String get route_naviRequiresFullRebuild;

  /// No description provided for @route_via.
  ///
  /// In ja, this message translates to:
  /// **'経由地'**
  String get route_via;

  /// No description provided for @route_directions.
  ///
  /// In ja, this message translates to:
  /// **'道順'**
  String get route_directions;

  /// No description provided for @location_permission_modal_title.
  ///
  /// In ja, this message translates to:
  /// **'地図でいまの場所を表示'**
  String get location_permission_modal_title;

  /// No description provided for @location_permission_modal_body.
  ///
  /// In ja, this message translates to:
  /// **'いまいる場所を地図上に示し、そこからルートを検索できます。Cluemap があなたの旅に寄り添うために、位置情報の許可をお願いします。'**
  String get location_permission_modal_body;

  /// No description provided for @location_permission_modal_allowButton.
  ///
  /// In ja, this message translates to:
  /// **'位置情報を許可する'**
  String get location_permission_modal_allowButton;

  /// No description provided for @location_permission_modal_dontShowAgain.
  ///
  /// In ja, this message translates to:
  /// **'次回から表示しない'**
  String get location_permission_modal_dontShowAgain;

  /// No description provided for @offline_modal_title.
  ///
  /// In ja, this message translates to:
  /// **'現在オフラインです'**
  String get offline_modal_title;

  /// No description provided for @offline_modal_body.
  ///
  /// In ja, this message translates to:
  /// **'地図やスポットの最新情報を読み込むにはネットワーク接続が必要です。接続を確認してからもう一度お試しください。'**
  String get offline_modal_body;

  /// No description provided for @offline_modal_okButton.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get offline_modal_okButton;

  /// No description provided for @route_locationPermissionDenied.
  ///
  /// In ja, this message translates to:
  /// **'ルート表示には位置情報の許可が必要です。'**
  String get route_locationPermissionDenied;

  /// No description provided for @route_locationPermissionPermanentlyDenied.
  ///
  /// In ja, this message translates to:
  /// **'位置情報がオフです。設定から許可してください。'**
  String get route_locationPermissionPermanentlyDenied;

  /// No description provided for @route_locationServiceDisabled.
  ///
  /// In ja, this message translates to:
  /// **'端末の位置情報サービスがオフです。オンにするとルートを表示できます。'**
  String get route_locationServiceDisabled;

  /// No description provided for @route_locationUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'現在地を取得できませんでした。もう一度お試しください。'**
  String get route_locationUnavailable;

  /// No description provided for @route_openSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get route_openSettings;

  /// No description provided for @route_stepEmpty.
  ///
  /// In ja, this message translates to:
  /// **'—'**
  String get route_stepEmpty;

  /// No description provided for @route_loadFailed.
  ///
  /// In ja, this message translates to:
  /// **'ルートを読み込めませんでした。'**
  String get route_loadFailed;

  /// No description provided for @route_retry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get route_retry;

  /// No description provided for @route_tryAnotherMode.
  ///
  /// In ja, this message translates to:
  /// **'別の手段で試す'**
  String get route_tryAnotherMode;

  /// No description provided for @route_openInExternalMaps.
  ///
  /// In ja, this message translates to:
  /// **'地図アプリで開く'**
  String get route_openInExternalMaps;

  /// No description provided for @route_transitNotConfigured.
  ///
  /// In ja, this message translates to:
  /// **'この環境では公共交通のルートを利用できません。'**
  String get route_transitNotConfigured;

  /// No description provided for @route_durationMinutes.
  ///
  /// In ja, this message translates to:
  /// **'{minutes}分'**
  String route_durationMinutes(int minutes);

  /// No description provided for @route_durationHoursMinutes.
  ///
  /// In ja, this message translates to:
  /// **'{hours}時間{minutes}分'**
  String route_durationHoursMinutes(int hours, int minutes);

  /// No description provided for @route_distanceKilometers.
  ///
  /// In ja, this message translates to:
  /// **'{km} km'**
  String route_distanceKilometers(String km);

  /// No description provided for @route_distanceMeters.
  ///
  /// In ja, this message translates to:
  /// **'{m} m'**
  String route_distanceMeters(int m);

  /// No description provided for @image_preview.
  ///
  /// In ja, this message translates to:
  /// **'画像プレビュー'**
  String get image_preview;

  /// No description provided for @image_addDescription.
  ///
  /// In ja, this message translates to:
  /// **'説明を追加（任意）'**
  String get image_addDescription;

  /// No description provided for @image_flashNotSupported.
  ///
  /// In ja, this message translates to:
  /// **'このカメラはフラッシュに対応していない可能性があります'**
  String get image_flashNotSupported;

  /// No description provided for @image_errorCapture.
  ///
  /// In ja, this message translates to:
  /// **'撮影エラー: {error}'**
  String image_errorCapture(String error);

  /// No description provided for @agent_camera.
  ///
  /// In ja, this message translates to:
  /// **'カメラ'**
  String get agent_camera;

  /// No description provided for @agent_gallery.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリー'**
  String get agent_gallery;

  /// No description provided for @agent_newChat.
  ///
  /// In ja, this message translates to:
  /// **'新しいチャット'**
  String get agent_newChat;

  /// No description provided for @agent_thinkingSteps.
  ///
  /// In ja, this message translates to:
  /// **'思考ステップ'**
  String get agent_thinkingSteps;

  /// No description provided for @agent_error_general.
  ///
  /// In ja, this message translates to:
  /// **'エラーが発生しました。'**
  String get agent_error_general;

  /// No description provided for @common_inputPlaceholder.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを入力...'**
  String get common_inputPlaceholder;

  /// No description provided for @common_comingSoon.
  ///
  /// In ja, this message translates to:
  /// **'準備中...'**
  String get common_comingSoon;

  /// No description provided for @common_separator.
  ///
  /// In ja, this message translates to:
  /// **'、'**
  String get common_separator;

  /// No description provided for @location_unknown.
  ///
  /// In ja, this message translates to:
  /// **'不明な場所'**
  String get location_unknown;

  /// No description provided for @agent_error_network.
  ///
  /// In ja, this message translates to:
  /// **'通信エラーが発生しました。'**
  String get agent_error_network;

  /// No description provided for @auth_createUser_step4_title.
  ///
  /// In ja, this message translates to:
  /// **'Cluemapを利用する目的は何ですか？'**
  String get auth_createUser_step4_title;

  /// No description provided for @auth_createUser_step4_instruction.
  ///
  /// In ja, this message translates to:
  /// **'該当するものをすべて選択してください'**
  String get auth_createUser_step4_instruction;

  /// No description provided for @auth_createUser_step4_option_travelCompanions.
  ///
  /// In ja, this message translates to:
  /// **'旅仲間を探したい'**
  String get auth_createUser_step4_option_travelCompanions;

  /// No description provided for @auth_createUser_step4_option_playmates.
  ///
  /// In ja, this message translates to:
  /// **'一緒に遊べる人を見つけたい'**
  String get auth_createUser_step4_option_playmates;

  /// No description provided for @auth_createUser_step4_option_killTime.
  ///
  /// In ja, this message translates to:
  /// **'暇つぶし'**
  String get auth_createUser_step4_option_killTime;

  /// No description provided for @auth_createUser_step4_option_romance.
  ///
  /// In ja, this message translates to:
  /// **'恋愛の出会いも見つけたい'**
  String get auth_createUser_step4_option_romance;

  /// No description provided for @auth_createUser_step4_option_travelJournal.
  ///
  /// In ja, this message translates to:
  /// **'旅の記録を残したい'**
  String get auth_createUser_step4_option_travelJournal;

  /// No description provided for @auth_createUser_step4_option_spotSearch.
  ///
  /// In ja, this message translates to:
  /// **'スポットの検索をしたい'**
  String get auth_createUser_step4_option_spotSearch;

  /// No description provided for @auth_createUser_step4_option_browseApp.
  ///
  /// In ja, this message translates to:
  /// **'とりあえずアプリを見てみたい'**
  String get auth_createUser_step4_option_browseApp;

  /// No description provided for @auth_createUser_step5_title.
  ///
  /// In ja, this message translates to:
  /// **'もうひとつ'**
  String get auth_createUser_step5_title;

  /// No description provided for @auth_createUser_step5_question.
  ///
  /// In ja, this message translates to:
  /// **'今回の旅で重視したいことは？'**
  String get auth_createUser_step5_question;

  /// No description provided for @auth_createUser_step5_option_relax.
  ///
  /// In ja, this message translates to:
  /// **'のんびり'**
  String get auth_createUser_step5_option_relax;

  /// No description provided for @auth_createUser_step5_option_eat.
  ///
  /// In ja, this message translates to:
  /// **'グルメ'**
  String get auth_createUser_step5_option_eat;

  /// No description provided for @auth_createUser_step5_option_discover.
  ///
  /// In ja, this message translates to:
  /// **'発見'**
  String get auth_createUser_step5_option_discover;

  /// No description provided for @post_card_authorUnknown.
  ///
  /// In ja, this message translates to:
  /// **'不明なユーザー'**
  String get post_card_authorUnknown;

  /// No description provided for @post_author_openProfile.
  ///
  /// In ja, this message translates to:
  /// **'プロフィールを表示'**
  String get post_author_openProfile;

  /// No description provided for @post_delete_confirm_title.
  ///
  /// In ja, this message translates to:
  /// **'投稿を削除'**
  String get post_delete_confirm_title;

  /// No description provided for @post_delete_confirm_body.
  ///
  /// In ja, this message translates to:
  /// **'この投稿を削除してよろしいですか？'**
  String get post_delete_confirm_body;

  /// No description provided for @post_delete_confirm_action.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get post_delete_confirm_action;

  /// No description provided for @post_delete_success.
  ///
  /// In ja, this message translates to:
  /// **'投稿を削除しました'**
  String get post_delete_success;

  /// No description provided for @post_delete_error.
  ///
  /// In ja, this message translates to:
  /// **'投稿を削除できませんでした。'**
  String get post_delete_error;

  /// No description provided for @calendar_day_today.
  ///
  /// In ja, this message translates to:
  /// **'今日'**
  String get calendar_day_today;

  /// No description provided for @calendar_day_tomorrow.
  ///
  /// In ja, this message translates to:
  /// **'明日'**
  String get calendar_day_tomorrow;

  /// No description provided for @calendar_header_search.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get calendar_header_search;

  /// No description provided for @calendar_header_add.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get calendar_header_add;

  /// No description provided for @calendar_coming_soon.
  ///
  /// In ja, this message translates to:
  /// **'準備中'**
  String get calendar_coming_soon;

  /// No description provided for @calendar_posts_loadError.
  ///
  /// In ja, this message translates to:
  /// **'読み込みに失敗しました'**
  String get calendar_posts_loadError;

  /// No description provided for @calendar_posts_empty_hint.
  ///
  /// In ja, this message translates to:
  /// **'投稿がありません'**
  String get calendar_posts_empty_hint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
