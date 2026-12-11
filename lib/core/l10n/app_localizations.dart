import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Scan. Report. Reunite.'**
  String get tagline;

  /// No description provided for @choose_lang.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get choose_lang;

  /// No description provided for @change_anytime.
  ///
  /// In en, this message translates to:
  /// **'Your language is set automatically. You can change it anytime from the menu.'**
  String get change_anytime;

  /// No description provided for @lang_ar_sub.
  ///
  /// In en, this message translates to:
  /// **'Arabic · RTL layout'**
  String get lang_ar_sub;

  /// No description provided for @lang_fr_sub.
  ///
  /// In en, this message translates to:
  /// **'French · LTR'**
  String get lang_fr_sub;

  /// No description provided for @lang_en_sub.
  ///
  /// In en, this message translates to:
  /// **'English · LTR'**
  String get lang_en_sub;

  /// No description provided for @welcome_back.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcome_back;

  /// No description provided for @sign_in_sub.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your tags and chats.'**
  String get sign_in_sub;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgot_pw.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgot_pw;

  /// No description provided for @sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get sign_in;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @create_account.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get create_account;

  /// No description provided for @create_account_title.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get create_account_title;

  /// No description provided for @create_account_sub.
  ///
  /// In en, this message translates to:
  /// **'Takes under a minute. Your contact details are never shown to finders.'**
  String get create_account_sub;

  /// No description provided for @full_name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get full_name;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @pw_helper.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get pw_helper;

  /// No description provided for @agree_rules.
  ///
  /// In en, this message translates to:
  /// **'I agree to the community rules and the privacy policy.'**
  String get agree_rules;

  /// No description provided for @finder_hint.
  ///
  /// In en, this message translates to:
  /// **'Found something? You don’t need an account — just scan the tag with your phone camera.'**
  String get finder_hint;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @your_profile.
  ///
  /// In en, this message translates to:
  /// **'YOUR FOUNDLY PROFILE'**
  String get your_profile;

  /// No description provided for @current_xp.
  ///
  /// In en, this message translates to:
  /// **'CURRENT XP'**
  String get current_xp;

  /// No description provided for @new_helper.
  ///
  /// In en, this message translates to:
  /// **'NEW HELPER'**
  String get new_helper;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @account_prefs.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT & PREFERENCES'**
  String get account_prefs;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notif_claim_xp.
  ///
  /// In en, this message translates to:
  /// **'Get the app & claim your XP'**
  String get notif_claim_xp;

  /// No description provided for @privacy_security.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get privacy_security;

  /// No description provided for @order_history.
  ///
  /// In en, this message translates to:
  /// **'Order history'**
  String get order_history;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @my_tags.
  ///
  /// In en, this message translates to:
  /// **'My tags'**
  String get my_tags;

  /// No description provided for @scan_portal.
  ///
  /// In en, this message translates to:
  /// **'Scan portal'**
  String get scan_portal;

  /// No description provided for @scan_mode_link.
  ///
  /// In en, this message translates to:
  /// **'Link a new tag'**
  String get scan_mode_link;

  /// No description provided for @scan_mode_link_sub.
  ///
  /// In en, this message translates to:
  /// **'I bought a Foundly tag'**
  String get scan_mode_link_sub;

  /// No description provided for @scan_mode_find.
  ///
  /// In en, this message translates to:
  /// **'I found an item'**
  String get scan_mode_find;

  /// No description provided for @scan_mode_find_sub.
  ///
  /// In en, this message translates to:
  /// **'Scan it to contact the owner'**
  String get scan_mode_find_sub;

  /// No description provided for @scan_find_title.
  ///
  /// In en, this message translates to:
  /// **'Scan the found tag'**
  String get scan_find_title;

  /// No description provided for @scan_find_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR on the item. No account needed.'**
  String get scan_find_subtitle;

  /// No description provided for @scan_enter_manual_finder.
  ///
  /// In en, this message translates to:
  /// **'Enter the code manually'**
  String get scan_enter_manual_finder;

  /// No description provided for @scan_invalid.
  ///
  /// In en, this message translates to:
  /// **'That QR code is not a Foundly tag.'**
  String get scan_invalid;

  /// No description provided for @scan_align_finder.
  ///
  /// In en, this message translates to:
  /// **'Align the found tag inside the frame'**
  String get scan_align_finder;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @finder_reward.
  ///
  /// In en, this message translates to:
  /// **'Finder reward'**
  String get finder_reward;

  /// No description provided for @privacy_settings.
  ///
  /// In en, this message translates to:
  /// **'Privacy settings'**
  String get privacy_settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @log_out.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get log_out;

  /// No description provided for @edit_profile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get edit_profile;

  /// No description provided for @save_changes.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get save_changes;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'PERMISSIONS'**
  String get permissions;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @camera_sub.
  ///
  /// In en, this message translates to:
  /// **'To scan and link tags'**
  String get camera_sub;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @location_sub.
  ///
  /// In en, this message translates to:
  /// **'Only while using the app'**
  String get location_sub;

  /// No description provided for @push_notif.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get push_notif;

  /// No description provided for @push_notif_sub.
  ///
  /// In en, this message translates to:
  /// **'Scans, messages, orders'**
  String get push_notif_sub;

  /// No description provided for @your_identity.
  ///
  /// In en, this message translates to:
  /// **'YOUR IDENTITY'**
  String get your_identity;

  /// No description provided for @show_first_name.
  ///
  /// In en, this message translates to:
  /// **'Show my first name'**
  String get show_first_name;

  /// No description provided for @show_first_name_sub.
  ///
  /// In en, this message translates to:
  /// **'Visible on finder page'**
  String get show_first_name_sub;

  /// No description provided for @hide_contact.
  ///
  /// In en, this message translates to:
  /// **'Hide email & phone'**
  String get hide_contact;

  /// No description provided for @hide_contact_sub.
  ///
  /// In en, this message translates to:
  /// **'Always on — cannot be turned off'**
  String get hide_contact_sub;

  /// No description provided for @blocked_users.
  ///
  /// In en, this message translates to:
  /// **'BLOCKED USERS'**
  String get blocked_users;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @your_data.
  ///
  /// In en, this message translates to:
  /// **'YOUR DATA'**
  String get your_data;

  /// No description provided for @download_data.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get download_data;

  /// No description provided for @usage_analytics.
  ///
  /// In en, this message translates to:
  /// **'Usage analytics'**
  String get usage_analytics;

  /// No description provided for @usage_analytics_sub.
  ///
  /// In en, this message translates to:
  /// **'Foundly uses Firebase Analytics to understand which features help people reunite items faster. We never record names, emails, phone numbers or message content.'**
  String get usage_analytics_sub;

  /// No description provided for @delete_account.
  ///
  /// In en, this message translates to:
  /// **'Request account deletion'**
  String get delete_account;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @delivery_note.
  ///
  /// In en, this message translates to:
  /// **'Delivery status is updated by the Foundly team.'**
  String get delivery_note;

  /// No description provided for @your_balance.
  ///
  /// In en, this message translates to:
  /// **'YOUR BALANCE'**
  String get your_balance;

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'LEVELS'**
  String get levels;

  /// No description provided for @how_to_earn.
  ///
  /// In en, this message translates to:
  /// **'HOW TO EARN & SPEND'**
  String get how_to_earn;

  /// No description provided for @awaiting_owner.
  ///
  /// In en, this message translates to:
  /// **'AWAITING OWNER'**
  String get awaiting_owner;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get common_required;

  /// No description provided for @common_error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get common_error;

  /// No description provided for @common_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get common_open;

  /// No description provided for @common_coming_soon.
  ///
  /// In en, this message translates to:
  /// **'coming soon'**
  String get common_coming_soon;

  /// No description provided for @tags_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the things you love protected.'**
  String get tags_subtitle;

  /// No description provided for @tag_add.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tag_add;

  /// No description provided for @tag_id.
  ///
  /// In en, this message translates to:
  /// **'Tag ID'**
  String get tag_id;

  /// No description provided for @tag_last_scan.
  ///
  /// In en, this message translates to:
  /// **'LAST SCAN'**
  String get tag_last_scan;

  /// No description provided for @tag_no_scans.
  ///
  /// In en, this message translates to:
  /// **'No scans yet'**
  String get tag_no_scans;

  /// No description provided for @tag_view_map.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get tag_view_map;

  /// No description provided for @tag_qr_code.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get tag_qr_code;

  /// No description provided for @tag_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tag_edit;

  /// No description provided for @tag_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tag_delete;

  /// No description provided for @tag_empty_title.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tag_empty_title;

  /// No description provided for @tag_empty_body.
  ///
  /// In en, this message translates to:
  /// **'Link your first tag to an item and give it a way home.'**
  String get tag_empty_body;

  /// No description provided for @tag_new_title.
  ///
  /// In en, this message translates to:
  /// **'Link new tag'**
  String get tag_new_title;

  /// No description provided for @tag_step2.
  ///
  /// In en, this message translates to:
  /// **'STEP 2 OF 2'**
  String get tag_step2;

  /// No description provided for @tag_code_optional.
  ///
  /// In en, this message translates to:
  /// **'Tag code (optional)'**
  String get tag_code_optional;

  /// No description provided for @tag_code_hint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to generate · e.g. TAG-MVUAAD6E'**
  String get tag_code_hint;

  /// No description provided for @tag_code_taken.
  ///
  /// In en, this message translates to:
  /// **'This tag code is already linked.'**
  String get tag_code_taken;

  /// No description provided for @tag_what.
  ///
  /// In en, this message translates to:
  /// **'WHAT ARE YOU PROTECTING?'**
  String get tag_what;

  /// No description provided for @tag_item_name.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get tag_item_name;

  /// No description provided for @tag_item_name_hint.
  ///
  /// In en, this message translates to:
  /// **'My phone'**
  String get tag_item_name_hint;

  /// No description provided for @tag_message.
  ///
  /// In en, this message translates to:
  /// **'Message shown to the finder'**
  String get tag_message;

  /// No description provided for @tag_message_hint.
  ///
  /// In en, this message translates to:
  /// **'Please scan & message me — I’ll thank you with a reward!'**
  String get tag_message_hint;

  /// No description provided for @tag_privacy_note.
  ///
  /// In en, this message translates to:
  /// **'No phone numbers or emails — chat keeps you private.'**
  String get tag_privacy_note;

  /// No description provided for @tag_allow_location.
  ///
  /// In en, this message translates to:
  /// **'Let finders share location'**
  String get tag_allow_location;

  /// No description provided for @tag_allow_location_sub.
  ///
  /// In en, this message translates to:
  /// **'Optional, permission-based'**
  String get tag_allow_location_sub;

  /// No description provided for @tag_show_name.
  ///
  /// In en, this message translates to:
  /// **'Show my first name'**
  String get tag_show_name;

  /// No description provided for @tag_show_name_sub.
  ///
  /// In en, this message translates to:
  /// **'Off by default'**
  String get tag_show_name_sub;

  /// No description provided for @tag_link.
  ///
  /// In en, this message translates to:
  /// **'Link & protect'**
  String get tag_link;

  /// No description provided for @tag_created.
  ///
  /// In en, this message translates to:
  /// **'Tag linked'**
  String get tag_created;

  /// No description provided for @tag_scan_opens.
  ///
  /// In en, this message translates to:
  /// **'Scan opens the private finder page'**
  String get tag_scan_opens;

  /// No description provided for @tag_preview_page.
  ///
  /// In en, this message translates to:
  /// **'Preview page'**
  String get tag_preview_page;

  /// No description provided for @tag_save_qr.
  ///
  /// In en, this message translates to:
  /// **'Save QR'**
  String get tag_save_qr;

  /// No description provided for @tag_saved_qr.
  ///
  /// In en, this message translates to:
  /// **'QR code saved to your device'**
  String get tag_saved_qr;

  /// No description provided for @tag_link_copied.
  ///
  /// In en, this message translates to:
  /// **'Finder link copied'**
  String get tag_link_copied;

  /// No description provided for @tag_disable_unlink.
  ///
  /// In en, this message translates to:
  /// **'Disable or unlink tag'**
  String get tag_disable_unlink;

  /// No description provided for @tag_delete_confirm.
  ///
  /// In en, this message translates to:
  /// **'Unlink this tag?'**
  String get tag_delete_confirm;

  /// No description provided for @tag_not_found.
  ///
  /// In en, this message translates to:
  /// **'Tag not found'**
  String get tag_not_found;

  /// No description provided for @scan_step.
  ///
  /// In en, this message translates to:
  /// **'STEP 1 OF 2'**
  String get scan_step;

  /// No description provided for @scan_align.
  ///
  /// In en, this message translates to:
  /// **'Align the QR code inside the frame'**
  String get scan_align;

  /// No description provided for @scan_title.
  ///
  /// In en, this message translates to:
  /// **'Scan your Foundly tag'**
  String get scan_title;

  /// No description provided for @scan_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code on your tag to link it to an item.'**
  String get scan_subtitle;

  /// No description provided for @scan_enter_manual.
  ///
  /// In en, this message translates to:
  /// **'Enter tag code manually'**
  String get scan_enter_manual;

  /// No description provided for @scan_helper.
  ///
  /// In en, this message translates to:
  /// **'The tag ID is printed under the QR, e.g. TAG-MVUAA D6E'**
  String get scan_helper;

  /// No description provided for @scan_helper_finder.
  ///
  /// In en, this message translates to:
  /// **'No account needed — the owner is notified and a private chat opens.'**
  String get scan_helper_finder;

  /// No description provided for @scan_code_label.
  ///
  /// In en, this message translates to:
  /// **'Enter tag code'**
  String get scan_code_label;

  /// No description provided for @scan_code_hint.
  ///
  /// In en, this message translates to:
  /// **'TAG-MVUAA D6E'**
  String get scan_code_hint;

  /// No description provided for @scan_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get scan_continue;

  /// No description provided for @scan_camera_error.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable on this device — enter the code manually.'**
  String get scan_camera_error;

  /// No description provided for @photo_camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photo_camera;

  /// No description provided for @photo_gallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photo_gallery;

  /// No description provided for @photo_add.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get photo_add;

  /// No description provided for @photo_up_to.
  ///
  /// In en, this message translates to:
  /// **'Up to'**
  String get photo_up_to;

  /// No description provided for @tag_item_photo.
  ///
  /// In en, this message translates to:
  /// **'Item picture'**
  String get tag_item_photo;

  /// No description provided for @tag_photo_add.
  ///
  /// In en, this message translates to:
  /// **'Add a picture'**
  String get tag_photo_add;

  /// No description provided for @tag_photo_change.
  ///
  /// In en, this message translates to:
  /// **'Change picture'**
  String get tag_photo_change;

  /// No description provided for @tag_photo_sub.
  ///
  /// In en, this message translates to:
  /// **'JPG or PNG · 1 photo'**
  String get tag_photo_sub;

  /// No description provided for @community_your_post.
  ///
  /// In en, this message translates to:
  /// **'YOUR POST'**
  String get community_your_post;

  /// No description provided for @post_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get post_edit;

  /// No description provided for @post_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get post_delete;

  /// No description provided for @post_delete_confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this report?'**
  String get post_delete_confirm;

  /// No description provided for @post_deleted.
  ///
  /// In en, this message translates to:
  /// **'Report deleted'**
  String get post_deleted;

  /// No description provided for @post_mark_recovered.
  ///
  /// In en, this message translates to:
  /// **'Mark as recovered'**
  String get post_mark_recovered;

  /// No description provided for @post_marked_recovered.
  ///
  /// In en, this message translates to:
  /// **'Marked as recovered'**
  String get post_marked_recovered;

  /// No description provided for @post_updated.
  ///
  /// In en, this message translates to:
  /// **'Report updated'**
  String get post_updated;

  /// No description provided for @post_edit_title.
  ///
  /// In en, this message translates to:
  /// **'Edit lost item'**
  String get post_edit_title;

  /// No description provided for @post_save.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get post_save;

  /// No description provided for @post_my_tags.
  ///
  /// In en, this message translates to:
  /// **'IS THIS ONE OF YOUR TAGS?'**
  String get post_my_tags;

  /// No description provided for @post_no_tags.
  ///
  /// In en, this message translates to:
  /// **'You have no tags yet — link one from My tags.'**
  String get post_no_tags;

  /// No description provided for @post_no_tag.
  ///
  /// In en, this message translates to:
  /// **'No tag'**
  String get post_no_tag;

  /// No description provided for @post_tag_linked.
  ///
  /// In en, this message translates to:
  /// **'LINKED TAG'**
  String get post_tag_linked;

  /// No description provided for @post_tag_hint.
  ///
  /// In en, this message translates to:
  /// **'Publishing applies the status you pick to this tag and shows the item on its finder page.'**
  String get post_tag_hint;

  /// No description provided for @status_protected.
  ///
  /// In en, this message translates to:
  /// **'PROTECTED'**
  String get status_protected;

  /// No description provided for @status_lost.
  ///
  /// In en, this message translates to:
  /// **'LOST'**
  String get status_lost;

  /// No description provided for @status_recovered.
  ///
  /// In en, this message translates to:
  /// **'RECOVERED'**
  String get status_recovered;

  /// No description provided for @status_disabled.
  ///
  /// In en, this message translates to:
  /// **'DISABLED'**
  String get status_disabled;

  /// No description provided for @cat_pets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get cat_pets;

  /// No description provided for @cat_keys.
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get cat_keys;

  /// No description provided for @cat_phones.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get cat_phones;

  /// No description provided for @cat_bags.
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get cat_bags;

  /// No description provided for @cat_wallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get cat_wallets;

  /// No description provided for @cat_luggage.
  ///
  /// In en, this message translates to:
  /// **'Luggage'**
  String get cat_luggage;

  /// No description provided for @xp_level_title.
  ///
  /// In en, this message translates to:
  /// **'YOUR FOUNDLY LEVEL'**
  String get xp_level_title;

  /// No description provided for @xp_new_protector.
  ///
  /// In en, this message translates to:
  /// **'New protector'**
  String get xp_new_protector;

  /// No description provided for @xp_lvl.
  ///
  /// In en, this message translates to:
  /// **'Lvl'**
  String get xp_lvl;

  /// No description provided for @community_overline.
  ///
  /// In en, this message translates to:
  /// **'COMMUNITY NETWORK'**
  String get community_overline;

  /// No description provided for @community_title.
  ///
  /// In en, this message translates to:
  /// **'Lost & found nearby'**
  String get community_title;

  /// No description provided for @community_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Help neighbors reunite with the things they care about.'**
  String get community_subtitle;

  /// No description provided for @community_search.
  ///
  /// In en, this message translates to:
  /// **'Search the community feed'**
  String get community_search;

  /// No description provided for @community_active_reports.
  ///
  /// In en, this message translates to:
  /// **'active reports'**
  String get community_active_reports;

  /// No description provided for @community_most_recent.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get community_most_recent;

  /// No description provided for @community_posted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get community_posted;

  /// No description provided for @community_last_seen.
  ///
  /// In en, this message translates to:
  /// **'LAST SEEN'**
  String get community_last_seen;

  /// No description provided for @community_seen_it.
  ///
  /// In en, this message translates to:
  /// **'I’ve seen it'**
  String get community_seen_it;

  /// No description provided for @community_post.
  ///
  /// In en, this message translates to:
  /// **'Post lost item'**
  String get community_post;

  /// No description provided for @community_empty_title.
  ///
  /// In en, this message translates to:
  /// **'No reports nearby yet'**
  String get community_empty_title;

  /// No description provided for @community_empty_body.
  ///
  /// In en, this message translates to:
  /// **'Be the first to post. Neighbors who spot your item can reach you.'**
  String get community_empty_body;

  /// No description provided for @community_clear_filters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get community_clear_filters;

  /// No description provided for @community_notified.
  ///
  /// In en, this message translates to:
  /// **'The owner has been notified'**
  String get community_notified;

  /// No description provided for @community_report.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get community_report;

  /// No description provided for @community_block.
  ///
  /// In en, this message translates to:
  /// **'Block poster'**
  String get community_block;

  /// No description provided for @post_title.
  ///
  /// In en, this message translates to:
  /// **'Post lost item'**
  String get post_title;

  /// No description provided for @post_category.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get post_category;

  /// No description provided for @post_add_photos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get post_add_photos;

  /// No description provided for @post_add_photos_sub.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 · JPG or PNG'**
  String get post_add_photos_sub;

  /// No description provided for @post_field_title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get post_field_title;

  /// No description provided for @post_field_title_hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Car keys — Toyota fob'**
  String get post_field_title_hint;

  /// No description provided for @post_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get post_description;

  /// No description provided for @post_description_hint.
  ///
  /// In en, this message translates to:
  /// **'Describe the item, its color, brand, or other details…'**
  String get post_description_hint;

  /// No description provided for @post_last_seen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get post_last_seen;

  /// No description provided for @post_last_seen_hint.
  ///
  /// In en, this message translates to:
  /// **'Hydra, Algiers'**
  String get post_last_seen_hint;

  /// No description provided for @post_use_location.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get post_use_location;

  /// No description provided for @post_privacy.
  ///
  /// In en, this message translates to:
  /// **'Your identity stays hidden. Replies arrive in an anonymous chat — don’t post phone numbers.'**
  String get post_privacy;

  /// No description provided for @post_publish.
  ///
  /// In en, this message translates to:
  /// **'Publish report'**
  String get post_publish;

  /// No description provided for @post_published.
  ///
  /// In en, this message translates to:
  /// **'Report published'**
  String get post_published;

  /// No description provided for @post_map_empty.
  ///
  /// In en, this message translates to:
  /// **'Set the last-seen place on the map'**
  String get post_map_empty;

  /// No description provided for @post_map_tap_hint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to move the pin'**
  String get post_map_tap_hint;

  /// No description provided for @post_approximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate area'**
  String get post_approximate;

  /// No description provided for @post_approximate_sub.
  ///
  /// In en, this message translates to:
  /// **'Also shows a circle around the pin'**
  String get post_approximate_sub;

  /// No description provided for @scan_location_title.
  ///
  /// In en, this message translates to:
  /// **'Share where you found it?'**
  String get scan_location_title;

  /// No description provided for @scan_location_sub.
  ///
  /// In en, this message translates to:
  /// **'Optional. The owner sees a pin on the map, never your name.'**
  String get scan_location_sub;

  /// No description provided for @scan_location_share.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get scan_location_share;

  /// No description provided for @scan_location_later.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get scan_location_later;

  /// No description provided for @scan_location_saved.
  ///
  /// In en, this message translates to:
  /// **'Location shared with the owner.'**
  String get scan_location_saved;

  /// No description provided for @scan_location_error.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable. You can still continue.'**
  String get scan_location_error;

  /// No description provided for @chat_directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get chat_directions;

  /// No description provided for @chat_location_shared.
  ///
  /// In en, this message translates to:
  /// **'Location shared'**
  String get chat_location_shared;

  /// No description provided for @chat_location_title.
  ///
  /// In en, this message translates to:
  /// **'Share a location?'**
  String get chat_location_title;

  /// No description provided for @chat_location_body.
  ///
  /// In en, this message translates to:
  /// **'Only the other person in this private chat can see the pin.'**
  String get chat_location_body;

  /// No description provided for @chat_location_attach.
  ///
  /// In en, this message translates to:
  /// **'Share location'**
  String get chat_location_attach;

  /// No description provided for @tag_scan_history.
  ///
  /// In en, this message translates to:
  /// **'SCAN HISTORY'**
  String get tag_scan_history;

  /// No description provided for @tag_scan_history_empty.
  ///
  /// In en, this message translates to:
  /// **'No scans yet. Every QR open will appear here.'**
  String get tag_scan_history_empty;

  /// No description provided for @tag_scan_location_shared.
  ///
  /// In en, this message translates to:
  /// **'Location shared'**
  String get tag_scan_location_shared;

  /// No description provided for @tag_scan_location_notifications.
  ///
  /// In en, this message translates to:
  /// **'Check notifications for the exact location'**
  String get tag_scan_location_notifications;

  /// No description provided for @tag_scan_no_location.
  ///
  /// In en, this message translates to:
  /// **'No location shared'**
  String get tag_scan_no_location;

  /// No description provided for @tag_scan_view_map.
  ///
  /// In en, this message translates to:
  /// **'View map'**
  String get tag_scan_view_map;

  /// No description provided for @tag_scan_anonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous finder'**
  String get tag_scan_anonymous;

  /// No description provided for @tag_scan_details.
  ///
  /// In en, this message translates to:
  /// **'Scan details'**
  String get tag_scan_details;

  /// No description provided for @tag_scan_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tag_scan_time;

  /// No description provided for @tag_scan_device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get tag_scan_device;

  /// No description provided for @tag_scan_browser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get tag_scan_browser;

  /// No description provided for @tag_scan_os.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get tag_scan_os;

  /// No description provided for @tag_scan_screen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get tag_scan_screen;

  /// No description provided for @tag_scan_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get tag_scan_language;

  /// No description provided for @tag_scan_timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get tag_scan_timezone;

  /// No description provided for @tag_scan_anonymous_id.
  ///
  /// In en, this message translates to:
  /// **'Anonymous ID'**
  String get tag_scan_anonymous_id;

  /// No description provided for @tag_scan_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get tag_scan_unknown;

  /// No description provided for @tag_scan_identity_note.
  ///
  /// In en, this message translates to:
  /// **'Name and email stay hidden until the finder creates a Foundly account.'**
  String get tag_scan_identity_note;

  /// No description provided for @tag_scan_ip_note.
  ///
  /// In en, this message translates to:
  /// **'IP address is not available inside the app.'**
  String get tag_scan_ip_note;

  /// No description provided for @chat_attach_photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chat_attach_photo;

  /// No description provided for @chat_attach_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get chat_attach_location;

  /// No description provided for @chat_photo_sent.
  ///
  /// In en, this message translates to:
  /// **'Photo sent'**
  String get chat_photo_sent;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
