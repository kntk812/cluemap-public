// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cluemap';

  @override
  String get hello => 'Hello';

  @override
  String get searchHint => 'Search locations...';

  @override
  String get settings => 'Settings';

  @override
  String get dm_list_title => 'Messages';

  @override
  String get chat_conversation_title => 'Conversation';

  @override
  String get chat_sample_conversation_title => 'Sample conversation';

  @override
  String get chat_list_empty_title => 'No messages yet';

  @override
  String get chat_list_empty_body => 'Your conversations will appear here.';

  @override
  String get chat_list_load_error => 'Could not load conversations.';

  @override
  String get chat_sync_failed_showing_cached =>
      'Sync failed. Showing cached data.';

  @override
  String get chat_list_retry => 'Retry';

  @override
  String get chat_group_default_name => 'Group chat';

  @override
  String chat_group_title_with_count(String name, int count) {
    return '$name ($count)';
  }

  @override
  String get chat_dm_peer_unknown => 'User';

  @override
  String get chat_message_hint => 'Message';

  @override
  String get chat_messages_empty => 'No messages yet.';

  @override
  String get chat_messages_load_error => 'Could not load messages.';

  @override
  String get chat_send_failed => 'Could not send message.';

  @override
  String get chat_send => 'Send';

  @override
  String get chat_tab_talk => 'Talk';

  @override
  String get chat_tab_posts => 'Posts';

  @override
  String get chat_posts_placeholder => 'Posts will appear here.';

  @override
  String get chat_group_no_channels => 'No channels for this group yet.';

  @override
  String get chat_folder_uncategorized => 'Uncategorized';

  @override
  String get chat_folder_empty => 'This folder is empty.';

  @override
  String get chat_channels_load_error => 'Could not load channels.';

  @override
  String get chat_thread_title => 'CLUEMAP • Replies';

  @override
  String get chat_thread_root_not_found => 'This message could not be found.';

  @override
  String chat_thread_reply_count(int count) {
    return '$count replies';
  }

  @override
  String chat_read_count(int count) {
    return 'Read $count';
  }

  @override
  String get chat_read => 'Read';

  @override
  String get chat_quote_deleted => 'Quoted message is unavailable.';

  @override
  String get chat_quote_replying_to => 'Replying with quote';

  @override
  String get chat_app_bar_search_messages => 'Search loaded messages';

  @override
  String get chat_app_bar_add_participants => 'New chat';

  @override
  String get chat_add_menu_create_dm => 'Create DM';

  @override
  String get chat_add_menu_create_group => 'Create group chat';

  @override
  String get chat_add_menu_create_folder => 'Create folder';

  @override
  String get chat_folder_create_title => 'Create folder';

  @override
  String get chat_folder_create_hint => 'Folder name';

  @override
  String get chat_folder_create_submit => 'Create';

  @override
  String get chat_folder_create_error => 'Could not create folder.';

  @override
  String get chat_folder_more_actions => 'Folder actions';

  @override
  String chat_folder_delete_confirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get chat_folder_delete_submit => 'Delete';

  @override
  String get chat_folder_delete_error => 'Could not delete folder.';

  @override
  String get dm_folder_item_subtitle => 'Open this folder to view chats.';

  @override
  String dm_folder_item_count(int count) {
    return '$count chats';
  }

  @override
  String get chat_add_users_title => 'New chat';

  @override
  String get chat_add_users_search_hint => 'Search by name or handle';

  @override
  String get chat_add_users_create => 'Create';

  @override
  String get chat_add_users_empty => 'No users available.';

  @override
  String get chat_add_users_load_error => 'Could not load users.';

  @override
  String get chat_add_users_create_error => 'Could not create the chat.';

  @override
  String get chat_messages_filter_sheet_title => 'Filter messages';

  @override
  String get chat_messages_filter_clear => 'Clear';

  @override
  String get chat_messages_filter_done => 'Done';

  @override
  String get chat_messages_no_search_results =>
      'No messages match this filter.';

  @override
  String get welcome_title => 'Cluemap';

  @override
  String get welcome_message => 'Welcome to your own new journey.';

  @override
  String get welcome_start => 'Start';

  @override
  String get auth_pleaseAuthenticate => 'Please authenticate';

  @override
  String get auth_phoneNumber => 'Phone Number';

  @override
  String get auth_errorInvalidPhoneNumber =>
      'Please enter your phone number in half-width digits';

  @override
  String get auth_errorPhoneNumberLength => 'Incorrect number of digits.';

  @override
  String get auth_errorCorrectPhoneNumber =>
      'Please enter a valid phone number';

  @override
  String get auth_errorSending => 'An error occurred during transmission.';

  @override
  String get auth_errorTerms => 'Could not open Terms of Service.';

  @override
  String get auth_errorPrivacy => 'Could not open Privacy Policy.';

  @override
  String get auth_errorCommunityGuidelines =>
      'Could not open Community Guidelines.';

  @override
  String get auth_termsListFinalSeparator => ', and ';

  @override
  String get auth_communityGuidelinesLink => 'Community Guidelines';

  @override
  String get auth_termsPrefix =>
      'By performing this operation, you agree to Cluemap\'s ';

  @override
  String get auth_termsLink => 'Terms of Service';

  @override
  String get auth_privacyLink => 'Privacy Policy';

  @override
  String get auth_termsSuffix => '.';

  @override
  String get auth_sendCode => 'Send Verification Message';

  @override
  String get auth_enterCode => 'Enter Code';

  @override
  String get auth_enterCodeDesc =>
      'Please enter the 6-digit verification code sent by SMS';

  @override
  String get auth_errorInvalidCode =>
      'Please enter the verification code in half-width digits';

  @override
  String get auth_resendError => 'An error occurred while resending.';

  @override
  String get auth_resendSuccess => 'Verification code resent';

  @override
  String get auth_resendButton => 'Resend Code';

  @override
  String get auth_next => 'Next';

  @override
  String get auth_createUser_complete => 'Done';

  @override
  String get auth_createUser_finalizeError =>
      'Could not save your profile. Please try again.';

  @override
  String get auth_createUser_profileRefreshError =>
      'Your profile was saved, but we couldn\'t refresh it. Please try again.';

  @override
  String get auth_createUser_saving => 'Saving…';

  @override
  String get auth_createUser_avatarUploadFailed =>
      'Could not upload your profile photo. Your profile was saved without it.';

  @override
  String get auth_createUser_avatarSourceCamera => 'Camera';

  @override
  String get auth_createUser_avatarSourceGallery => 'Photo library';

  @override
  String get auth_createUser_cropTitle => 'Adjust photo';

  @override
  String get auth_selectCountry => 'Select Country/Region';

  @override
  String get auth_searchCountry => 'Search country name or code';

  @override
  String get auth_createUser_step1_title => 'Please tell us your name';

  @override
  String get auth_createUser_nameLabel => 'Name';

  @override
  String get auth_createUser_nameHint => 'Name shown on your profile';

  @override
  String get auth_createUser_errorNameEmpty => 'Please enter your name';

  @override
  String auth_createUser_errorNameTooLong(int max) {
    return 'Name must be $max characters or less';
  }

  @override
  String get auth_createUser_step2_title => 'Please enter your date of birth';

  @override
  String get auth_createUser_step2_subtitle =>
      'We use this to keep the app appropriate for your age.';

  @override
  String get auth_createUser_birthdateLabel => 'Birthdate';

  @override
  String get auth_createUser_birthdateHint => 'Select your birthdate';

  @override
  String get auth_createUser_birthdateSelect => 'Pick a date';

  @override
  String get auth_createUser_birthdateLockedNotice =>
      'This cannot be changed after you complete your profile.';

  @override
  String get auth_createUser_birthdatePickerDone => 'Done';

  @override
  String get auth_createUser_birthdatePickerCancel => 'Cancel';

  @override
  String auth_createUser_birthdateAgeConfirm(int age) {
    return 'I am $age years old.';
  }

  @override
  String get auth_createUser_errorBirthdateEmpty =>
      'Please select your birthdate';

  @override
  String get auth_createUser_errorBirthdateInFuture =>
      'You can\'t select a future date';

  @override
  String get auth_createUser_errorBirthdateTooYoung =>
      'You must be 13 or older to use this service';

  @override
  String auth_createUser_errorBirthdateTooOld(int maxAge) {
    return 'Please select a birthdate within $maxAge years';
  }

  @override
  String get auth_createUser_step3_title => 'Set a profile photo (optional)';

  @override
  String get auth_createUser_photoHint => 'You can change it later';

  @override
  String get auth_createUser_photoSelect => 'Choose photo';

  @override
  String get auth_createUser_photoChange => 'Change photo';

  @override
  String get auth_createUser_photoRemove => 'Remove photo';

  @override
  String get auth_skip => 'Skip';

  @override
  String get home_searchPlaceholder => 'Where do you want to go?';

  @override
  String get home_sheetPoc_openSheetB => 'Open Sheet B';

  @override
  String get home_sheetPoc_back => 'Back';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_explorer => 'Explorer';

  @override
  String get nav_add => 'Create';

  @override
  String get nav_mail => 'Mail';

  @override
  String get nav_calendar => 'Calendar';

  @override
  String get nav_talk => 'Talk';

  @override
  String get nav_plan => 'Plan';

  @override
  String get nav_account => 'Account';

  @override
  String get account_loading => 'Account (Loading)';

  @override
  String get account_title => 'Account';

  @override
  String get account_logout => 'Logout';

  @override
  String get account_delete => 'Delete Account';

  @override
  String get account_deleteConfirm =>
      'Are you sure you want to delete your account?\nThis operation cannot be undone.';

  @override
  String get account_cancel => 'Cancel';

  @override
  String get account_confirmDelete => 'Delete';

  @override
  String account_errorDelete(String error) {
    return 'Failed to delete account: $error';
  }

  @override
  String get account_settings_title => 'Account settings';

  @override
  String get account_settings_language => 'Language';

  @override
  String get account_settings_languageEnglish => 'English';

  @override
  String get account_settings_languageJapanese => 'Japanese';

  @override
  String get account_settings_sectionAccount => 'Account';

  @override
  String get account_settings_sectionLegal => 'Legal';

  @override
  String get account_profile_tabPosts => 'Posts';

  @override
  String get account_profile_tabProfile => 'Profile';

  @override
  String get account_posts_emptyTitle => 'No photo posts yet';

  @override
  String get account_posts_emptyBody => 'Posts with images will appear here.';

  @override
  String get account_profile_dataEmpty => 'No profile details to show.';

  @override
  String get account_profile_loadError => 'Could not load profile.';

  @override
  String get account_profile_statPosts => 'Posts';

  @override
  String get account_profile_statMeets => 'Meets';

  @override
  String get account_profile_statFollowers => 'Followers';

  @override
  String get account_profile_avatarRemove => 'Remove profile photo';

  @override
  String get account_profile_avatarRemoveDialogBody =>
      'Your current profile photo will be removed.';

  @override
  String get account_profile_avatarUpdateFailed =>
      'Could not update profile photo.';

  @override
  String get account_posts_layoutList => 'List';

  @override
  String get account_posts_layoutGrid => 'Grid';

  @override
  String get account_posts_showAsList => 'Show as list';

  @override
  String get account_posts_showAsGrid => 'Show as grid';

  @override
  String get location_custom => 'Custom Location';

  @override
  String get location_category => 'Location';

  @override
  String get location_route => 'Route';

  @override
  String get location_post => 'Post';

  @override
  String get location_search => 'Search';

  @override
  String get map_placeResolveFailed =>
      'Could not get coordinates for this place. Try another suggestion.';

  @override
  String get route_car => 'Car';

  @override
  String get route_walk => 'Walk';

  @override
  String get route_bike => 'Bike';

  @override
  String get route_transit => 'Transit';

  @override
  String get route_startNavi => 'Start Navi';

  @override
  String get route_waypointOrigin => 'Origin';

  @override
  String get route_naviStartFailed => 'Could not start navigation.';

  @override
  String get route_naviRequiresFullRebuild =>
      'Fully stop the app and run it again. Hot restart does not load turn-by-turn navigation.';

  @override
  String get route_via => 'Waypoint';

  @override
  String get route_directions => 'Directions';

  @override
  String get location_permission_modal_title => 'Your place on the map';

  @override
  String get location_permission_modal_body =>
      'See where you are and plan routes from your current spot. Cluemap uses your location to make the map feel personal and effortless.';

  @override
  String get location_permission_modal_allowButton => 'Allow location access';

  @override
  String get location_permission_modal_dontShowAgain =>
      'Don\'t show this again';

  @override
  String get offline_modal_title => 'You\'re offline right now';

  @override
  String get offline_modal_body =>
      'A network connection is required to load new map and place data. Please check your connection and try again.';

  @override
  String get offline_modal_okButton => 'OK';

  @override
  String get route_locationPermissionDenied =>
      'Allow location access to view routes.';

  @override
  String get route_locationPermissionPermanentlyDenied =>
      'Location access is turned off. Enable it in Settings.';

  @override
  String get route_locationServiceDisabled =>
      'Turn on location services to plan a route.';

  @override
  String get route_locationUnavailable =>
      'Could not get your current location. Please try again.';

  @override
  String get route_openSettings => 'Settings';

  @override
  String get route_stepEmpty => '—';

  @override
  String get route_loadFailed => 'Could not load this route.';

  @override
  String get route_retry => 'Retry';

  @override
  String get route_tryAnotherMode => 'Try another mode';

  @override
  String get route_openInExternalMaps => 'Open in Maps';

  @override
  String get route_transitNotConfigured =>
      'Transit routing is not available in this build.';

  @override
  String route_durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String route_durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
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
  String get image_preview => 'Image Preview';

  @override
  String get image_addDescription => 'Add description (optional)';

  @override
  String get image_flashNotSupported => 'This camera may not support flash';

  @override
  String image_errorCapture(String error) {
    return 'Capture error: $error';
  }

  @override
  String get agent_camera => 'Camera';

  @override
  String get agent_gallery => 'Gallery';

  @override
  String get agent_newChat => 'New Chat';

  @override
  String get agent_thinkingSteps => 'Thinking Steps';

  @override
  String get agent_error_general => 'An error occurred.';

  @override
  String get common_inputPlaceholder => 'Enter message...';

  @override
  String get common_comingSoon => 'Coming Soon...';

  @override
  String get common_separator => ', ';

  @override
  String get location_unknown => 'Unknown Location';

  @override
  String get agent_error_network => 'Network error occurred.';

  @override
  String get auth_createUser_step4_title =>
      'What is your purpose for using Cluemap?';

  @override
  String get auth_createUser_step4_instruction => 'Select all that apply.';

  @override
  String get auth_createUser_step4_option_travelCompanions =>
      'Find travel companions';

  @override
  String get auth_createUser_step4_option_playmates =>
      'Find people to hang out with';

  @override
  String get auth_createUser_step4_option_killTime => 'Passing time';

  @override
  String get auth_createUser_step4_option_romance =>
      'Also interested in dating';

  @override
  String get auth_createUser_step4_option_travelJournal =>
      'Keep a record of my travels';

  @override
  String get auth_createUser_step4_option_spotSearch => 'Search for spots';

  @override
  String get auth_createUser_step4_option_browseApp =>
      'Just want to look around the app';

  @override
  String get auth_createUser_step5_title => 'One more';

  @override
  String get auth_createUser_step5_question =>
      'What are you looking for on this trip?';

  @override
  String get auth_createUser_step5_option_relax => 'Relax';

  @override
  String get auth_createUser_step5_option_eat => 'Food';

  @override
  String get auth_createUser_step5_option_discover => 'Discover';

  @override
  String get post_card_authorUnknown => 'Unknown user';

  @override
  String get post_author_openProfile => 'View profile';

  @override
  String get post_delete_confirm_title => 'Delete post';

  @override
  String get post_delete_confirm_body =>
      'Are you sure you want to delete this post?';

  @override
  String get post_delete_confirm_action => 'Delete';

  @override
  String get post_delete_success => 'Post deleted.';

  @override
  String get post_delete_error => 'Could not delete the post.';

  @override
  String get calendar_day_today => 'Today';

  @override
  String get calendar_day_tomorrow => 'Tomorrow';

  @override
  String get calendar_header_search => 'Search';

  @override
  String get calendar_header_add => 'Add';

  @override
  String get calendar_coming_soon => 'Coming soon';

  @override
  String get calendar_posts_loadError => 'Failed to load posts';

  @override
  String get calendar_posts_empty_hint => 'No posts';
}
