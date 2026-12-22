import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_nl.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('nl'),
  ];

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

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

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String welcomeBack(String name);

  /// No description provided for @incorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. Please try again.'**
  String get incorrectCredentials;

  /// No description provided for @cannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to the server. Check your network.'**
  String get cannotConnect;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed: {error}'**
  String loginFailed(String error);

  /// No description provided for @householdLogin.
  ///
  /// In en, this message translates to:
  /// **'Household Login'**
  String get householdLogin;

  /// No description provided for @householdChores.
  ///
  /// In en, this message translates to:
  /// **'Household Chores'**
  String get householdChores;

  /// No description provided for @addNewChore.
  ///
  /// In en, this message translates to:
  /// **'Add New Chore'**
  String get addNewChore;

  /// No description provided for @editChore.
  ///
  /// In en, this message translates to:
  /// **'Edit Chore'**
  String get editChore;

  /// No description provided for @saveChore.
  ///
  /// In en, this message translates to:
  /// **'Save Chore'**
  String get saveChore;

  /// No description provided for @updateChore.
  ///
  /// In en, this message translates to:
  /// **'Update Chore'**
  String get updateChore;

  /// No description provided for @choreAdded.
  ///
  /// In en, this message translates to:
  /// **'Chore added!'**
  String get choreAdded;

  /// No description provided for @choreUpdated.
  ///
  /// In en, this message translates to:
  /// **'Chore updated!'**
  String get choreUpdated;

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String failedToSave(String error);

  /// No description provided for @choreTitle.
  ///
  /// In en, this message translates to:
  /// **'Chore Title (e.g. Clean Toilet)'**
  String get choreTitle;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get titleRequired;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get description;

  /// No description provided for @defaultAssignee.
  ///
  /// In en, this message translates to:
  /// **'Default Assignee'**
  String get defaultAssignee;

  /// No description provided for @unassignedAnyone.
  ///
  /// In en, this message translates to:
  /// **'Unassigned (Anyone)'**
  String get unassignedAnyone;

  /// No description provided for @oneTimeOverride.
  ///
  /// In en, this message translates to:
  /// **'One-Time Override (This cycle only)'**
  String get oneTimeOverride;

  /// No description provided for @noneUseDefault.
  ///
  /// In en, this message translates to:
  /// **'None (Use Default)'**
  String get noneUseDefault;

  /// No description provided for @desiredInterval.
  ///
  /// In en, this message translates to:
  /// **'Repeat every'**
  String get desiredInterval;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @maxDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get maxDeadline;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @seasonOverrides.
  ///
  /// In en, this message translates to:
  /// **'Season-Specific Overrides'**
  String get seasonOverrides;

  /// No description provided for @seasonOverridesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Override interval per season (0 = use default)'**
  String get seasonOverridesSubtitle;

  /// No description provided for @spring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get spring;

  /// No description provided for @summer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get summer;

  /// No description provided for @autumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get autumn;

  /// No description provided for @winter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get winter;

  /// No description provided for @seasonFieldHint.
  ///
  /// In en, this message translates to:
  /// **'0 = use default'**
  String get seasonFieldHint;

  /// No description provided for @intervalDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get intervalDays;

  /// No description provided for @intervalWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get intervalWeeks;

  /// No description provided for @intervalMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get intervalMonths;

  /// No description provided for @intervalQuarters.
  ///
  /// In en, this message translates to:
  /// **'Quarters'**
  String get intervalQuarters;

  /// No description provided for @intervalYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get intervalYears;

  /// No description provided for @completeChore.
  ///
  /// In en, this message translates to:
  /// **'Complete: {title}'**
  String completeChore(String title);

  /// No description provided for @markingTaskAsDone.
  ///
  /// In en, this message translates to:
  /// **'Marking this task as done! Feel free to add proof.'**
  String get markingTaskAsDone;

  /// No description provided for @attachBeforePhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach \"Before\" Photo'**
  String get attachBeforePhoto;

  /// No description provided for @beforePhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'Before Photo Selected!'**
  String get beforePhotoSelected;

  /// No description provided for @attachAfterPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach \"After\" Photo'**
  String get attachAfterPhoto;

  /// No description provided for @afterPhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'After Photo Selected!'**
  String get afterPhotoSelected;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ran out of soap!'**
  String get notesHint;

  /// No description provided for @submitCompletion.
  ///
  /// In en, this message translates to:
  /// **'Submit Completion'**
  String get submitCompletion;

  /// No description provided for @failedToSubmit.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit: {error}'**
  String failedToSubmit(String error);

  /// No description provided for @taskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Awesome! Task completed.'**
  String get taskCompleted;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @deleteChore.
  ///
  /// In en, this message translates to:
  /// **'Delete Chore'**
  String get deleteChore;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This cannot be undone.'**
  String deleteConfirm(String title);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @choreDeleted.
  ///
  /// In en, this message translates to:
  /// **'Chore deleted.'**
  String get choreDeleted;

  /// No description provided for @failedToDelete.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete: {error}'**
  String failedToDelete(String error);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History: {title}'**
  String history(String title);

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No completions recorded yet.'**
  String get noHistoryYet;

  /// No description provided for @failedToLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Failed to load history: {error}'**
  String failedToLoadHistory(String error);

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownUser;

  /// No description provided for @covering.
  ///
  /// In en, this message translates to:
  /// **'{name} (Covering)'**
  String covering(String name);

  /// No description provided for @neverCompleted.
  ///
  /// In en, this message translates to:
  /// **'Never completed'**
  String get neverCompleted;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'{days}d overdue'**
  String overdue(int days);

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days}d'**
  String dueInDays(int days);

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get viewHistory;

  /// No description provided for @editChoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit chore'**
  String get editChoreTooltip;

  /// No description provided for @deleteChoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete chore'**
  String get deleteChoreTooltip;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageDutch.
  ///
  /// In en, this message translates to:
  /// **'Nederlands'**
  String get languageDutch;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @houseConfiguration.
  ///
  /// In en, this message translates to:
  /// **'House Configuration'**
  String get houseConfiguration;

  /// No description provided for @houseName.
  ///
  /// In en, this message translates to:
  /// **'House Name'**
  String get houseName;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @activeHouse.
  ///
  /// In en, this message translates to:
  /// **'Active House'**
  String get activeHouse;

  /// No description provided for @houseAdded.
  ///
  /// In en, this message translates to:
  /// **'House added!'**
  String get houseAdded;

  /// No description provided for @houseUpdated.
  ///
  /// In en, this message translates to:
  /// **'House updated!'**
  String get houseUpdated;

  /// No description provided for @houseDeleted.
  ///
  /// In en, this message translates to:
  /// **'House deleted.'**
  String get houseDeleted;

  /// No description provided for @deleteHouse.
  ///
  /// In en, this message translates to:
  /// **'Delete House'**
  String get deleteHouse;

  /// No description provided for @deleteHouseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String deleteHouseConfirm(Object name);

  /// No description provided for @deleteHouseFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete house: {error}'**
  String deleteHouseFailed(Object error);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String saveFailed(Object error);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @enterHouseNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, Office, Grandma\'s'**
  String get enterHouseNameHint;

  /// No description provided for @enterServerUrlHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. http://127.0.0.1:9010'**
  String get enterServerUrlHint;

  /// No description provided for @invalidUrlError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL'**
  String get invalidUrlError;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @pastDeadline.
  ///
  /// In en, this message translates to:
  /// **'{days}d past deadline'**
  String pastDeadline(int days);

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App v'**
  String get appVersionLabel;

  /// No description provided for @versionWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Version Warning'**
  String get versionWarningTitle;

  /// No description provided for @versionEndpointNotFound.
  ///
  /// In en, this message translates to:
  /// **'This server does not report its version. It may be outdated. Continue anyway?'**
  String get versionEndpointNotFound;

  /// No description provided for @versionCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify server version. Continue anyway?'**
  String get versionCheckFailed;

  /// No description provided for @continueAnyway.
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get continueAnyway;

  /// No description provided for @appTooOld.
  ///
  /// In en, this message translates to:
  /// **'App needs updating'**
  String get appTooOld;

  /// No description provided for @appTooOldDetail.
  ///
  /// In en, this message translates to:
  /// **'Your app (v{appVersion}) is too old for this server (v{serverVersion}). Please update the app.'**
  String appTooOldDetail(String appVersion, String serverVersion);

  /// No description provided for @serverTooOld.
  ///
  /// In en, this message translates to:
  /// **'Server needs updating'**
  String get serverTooOld;

  /// No description provided for @serverTooOldDetail.
  ///
  /// In en, this message translates to:
  /// **'Your server (v{serverVersion}) is too old for this app (v{appVersion}). Please update the server.'**
  String serverTooOldDetail(String serverVersion, String appVersion);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @manageUsers.
  ///
  /// In en, this message translates to:
  /// **'Manage Users'**
  String get manageUsers;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get editUser;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get deleteUser;

  /// No description provided for @deleteUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String deleteUserConfirm(String name);

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted.'**
  String get userDeleted;

  /// No description provided for @userAdded.
  ///
  /// In en, this message translates to:
  /// **'User added!'**
  String get userAdded;

  /// No description provided for @userUpdated.
  ///
  /// In en, this message translates to:
  /// **'User updated!'**
  String get userUpdated;

  /// No description provided for @adminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminBadge;

  /// No description provided for @adminBadgeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Can manage users and settings'**
  String get adminBadgeSubtitle;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get userName;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @passwordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get passwordConfirm;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters'**
  String get passwordTooShort;

  /// No description provided for @cannotDeleteSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot delete your own account'**
  String get cannotDeleteSelf;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get youLabel;

  /// No description provided for @dashboardOverview.
  ///
  /// In en, this message translates to:
  /// **'Today at home'**
  String get dashboardOverview;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{houseName} is active. Signed in as {userName}.'**
  String dashboardSubtitle(String houseName, String userName);

  /// No description provided for @dashboardSubtitleNoUser.
  ///
  /// In en, this message translates to:
  /// **'{houseName} is active.'**
  String dashboardSubtitleNoUser(String houseName);

  /// No description provided for @assignedToMe.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get assignedToMe;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @critical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get critical;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get filterMine;

  /// No description provided for @filterNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get filterNeedsAttention;

  /// No description provided for @filterCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get filterCritical;

  /// No description provided for @gettingStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your first routine'**
  String get gettingStartedTitle;

  /// No description provided for @gettingStartedBody.
  ///
  /// In en, this message translates to:
  /// **'Add a chore, choose how often it should happen, and assign it to someone. Once it is completed, the dashboard automatically schedules the next due date.'**
  String get gettingStartedBody;

  /// No description provided for @addFirstChore.
  ///
  /// In en, this message translates to:
  /// **'Add first chore'**
  String get addFirstChore;

  /// No description provided for @gettingStartedAddChoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Create practical chores'**
  String get gettingStartedAddChoreTitle;

  /// No description provided for @gettingStartedAddChoreBody.
  ///
  /// In en, this message translates to:
  /// **'Use clear names, normal intervals, hard deadlines, and optional seasonal overrides for jobs that change through the year.'**
  String get gettingStartedAddChoreBody;

  /// No description provided for @gettingStartedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Add household members'**
  String get gettingStartedUsersTitle;

  /// No description provided for @gettingStartedUsersBody.
  ///
  /// In en, this message translates to:
  /// **'Admins can add users, set admins, and assign recurring ownership so everyone sees what belongs to them.'**
  String get gettingStartedUsersBody;

  /// No description provided for @gettingStartedCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a chore to complete it'**
  String get gettingStartedCompleteTitle;

  /// No description provided for @gettingStartedCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'You can mark a chore done, add notes or photos, and complete it on behalf of someone else when needed.'**
  String get gettingStartedCompleteBody;

  /// No description provided for @dashboardHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How this dashboard works'**
  String get dashboardHelpTitle;

  /// No description provided for @dashboardHelpFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Use filters to focus'**
  String get dashboardHelpFiltersTitle;

  /// No description provided for @dashboardHelpFiltersBody.
  ///
  /// In en, this message translates to:
  /// **'Mine shows your assigned work, Attention shows due or overdue chores, and Critical shows chores past the hard deadline.'**
  String get dashboardHelpFiltersBody;

  /// No description provided for @noFilteredChoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this view'**
  String get noFilteredChoresTitle;

  /// No description provided for @noFilteredChoresBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter or season, or enjoy the rare peace of an empty list.'**
  String get noFilteredChoresBody;

  /// No description provided for @completedBy.
  ///
  /// In en, this message translates to:
  /// **'Completed by'**
  String get completedBy;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @completionUndone.
  ///
  /// In en, this message translates to:
  /// **'Completion undone.'**
  String get completionUndone;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @noPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get noPermission;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The photo is too large for the server.'**
  String get photoTooLarge;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @connectionProblem.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Showing the last known list.'**
  String get connectionProblem;

  /// No description provided for @quickComplete.
  ///
  /// In en, this message translates to:
  /// **'Quick complete'**
  String get quickComplete;

  /// No description provided for @taskActions.
  ///
  /// In en, this message translates to:
  /// **'Chore actions'**
  String get taskActions;

  /// No description provided for @cleaner.
  ///
  /// In en, this message translates to:
  /// **'Cleaner'**
  String get cleaner;

  /// No description provided for @cleanerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Can only view and complete chores marked for cleaners'**
  String get cleanerSubtitle;

  /// No description provided for @allSeasonsOption.
  ///
  /// In en, this message translates to:
  /// **'All year'**
  String get allSeasonsOption;

  /// No description provided for @outOfSeasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of season ({count})'**
  String outOfSeasonTitle(int count);

  /// No description provided for @outOfSeasonBody.
  ///
  /// In en, this message translates to:
  /// **'These chores return when their season starts.'**
  String get outOfSeasonBody;

  /// No description provided for @outOfSeasonHint.
  ///
  /// In en, this message translates to:
  /// **'This chore is paused until the chosen season starts. You can find it at the bottom of the dashboard.'**
  String get outOfSeasonHint;

  /// No description provided for @appMenu.
  ///
  /// In en, this message translates to:
  /// **'App menu'**
  String get appMenu;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettings;

  /// No description provided for @dashboardPreferences.
  ///
  /// In en, this message translates to:
  /// **'Dashboard preferences'**
  String get dashboardPreferences;

  /// No description provided for @taskHistory.
  ///
  /// In en, this message translates to:
  /// **'Chore history'**
  String get taskHistory;

  /// No description provided for @roomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooms and focus zones'**
  String get roomsTitle;

  /// No description provided for @installApp.
  ///
  /// In en, this message translates to:
  /// **'Install or connect a phone'**
  String get installApp;

  /// No description provided for @allRooms.
  ///
  /// In en, this message translates to:
  /// **'All rooms'**
  String get allRooms;

  /// No description provided for @noCleanerTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'No cleaner chores yet'**
  String get noCleanerTasksTitle;

  /// No description provided for @noCleanerTasksBody.
  ///
  /// In en, this message translates to:
  /// **'A household member can add chores to this list by switching on the cleaner option for a chore.'**
  String get noCleanerTasksBody;

  /// No description provided for @celebration1.
  ///
  /// In en, this message translates to:
  /// **'Nice work. One chore less!'**
  String get celebration1;

  /// No description provided for @templateTitle.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get templateTitle;

  /// No description provided for @templateLabel.
  ///
  /// In en, this message translates to:
  /// **'Common chores'**
  String get templateLabel;

  /// No description provided for @showInCleanerList.
  ///
  /// In en, this message translates to:
  /// **'Show in cleaner list'**
  String get showInCleanerList;

  /// No description provided for @showInCleanerListBody.
  ///
  /// In en, this message translates to:
  /// **'Cleaner users can view and complete this chore.'**
  String get showInCleanerListBody;

  /// No description provided for @noRoomsYet.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet. You can add rooms from the app menu later.'**
  String get noRoomsYet;

  /// No description provided for @assignToRooms.
  ///
  /// In en, this message translates to:
  /// **'Assign to rooms'**
  String get assignToRooms;

  /// No description provided for @assignToRoomsEdit.
  ///
  /// In en, this message translates to:
  /// **'Selecting multiple rooms updates this chore and creates independent copies for the extra rooms.'**
  String get assignToRoomsEdit;

  /// No description provided for @assignToRoomsNew.
  ///
  /// In en, this message translates to:
  /// **'Selecting multiple rooms creates an independent chore for each room.'**
  String get assignToRoomsNew;

  /// No description provided for @noRoom.
  ///
  /// In en, this message translates to:
  /// **'No room'**
  String get noRoom;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 or more'**
  String get invalidNumber;

  /// No description provided for @deadlineBeforeInterval.
  ///
  /// In en, this message translates to:
  /// **'Must be at least the interval'**
  String get deadlineBeforeInterval;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @noCompletedTasks.
  ///
  /// In en, this message translates to:
  /// **'No completed chores yet.'**
  String get noCompletedTasks;

  /// No description provided for @deletedTask.
  ///
  /// In en, this message translates to:
  /// **'Deleted chore'**
  String get deletedTask;

  /// No description provided for @completedByLine.
  ///
  /// In en, this message translates to:
  /// **'{date} by {name}'**
  String completedByLine(String date, String name);

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to your household server'**
  String get connectTitle;

  /// No description provided for @connectBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the address of your server once. Ask the person who set it up if you are not sure.'**
  String get connectBody;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Set server address'**
  String get connectButton;

  /// No description provided for @switchHouse.
  ///
  /// In en, this message translates to:
  /// **'Switch house'**
  String get switchHouse;

  /// No description provided for @addHouse.
  ///
  /// In en, this message translates to:
  /// **'Add house'**
  String get addHouse;

  /// No description provided for @editHouse.
  ///
  /// In en, this message translates to:
  /// **'Edit house'**
  String get editHouse;

  /// No description provided for @housesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a house to make it active.'**
  String get housesHint;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @serverNotVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Server not found'**
  String get serverNotVerifiedTitle;

  /// No description provided for @serverNotVerified.
  ///
  /// In en, this message translates to:
  /// **'No Household Chores server answered at this address. Check the address and port, and that this device is on the same network.'**
  String get serverNotVerified;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @mobileReminders.
  ///
  /// In en, this message translates to:
  /// **'Mobile reminders'**
  String get mobileReminders;

  /// No description provided for @mobileRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders are planned on each phone, up to 30 days ahead. Opening the app keeps them up to date.'**
  String get mobileRemindersBody;

  /// No description provided for @enableMobileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable mobile notifications'**
  String get enableMobileNotifications;

  /// No description provided for @onlyNotifyAssigned.
  ///
  /// In en, this message translates to:
  /// **'Only notify the assigned person'**
  String get onlyNotifyAssigned;

  /// No description provided for @dailyReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder time'**
  String get dailyReminderTime;

  /// No description provided for @showCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Show Complete button'**
  String get showCompleteAction;

  /// No description provided for @showCompleteActionBody.
  ///
  /// In en, this message translates to:
  /// **'Complete a chore straight from its notification.'**
  String get showCompleteActionBody;

  /// No description provided for @reminderTriggers.
  ///
  /// In en, this message translates to:
  /// **'What should trigger reminders'**
  String get reminderTriggers;

  /// No description provided for @triggerOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue or never completed'**
  String get triggerOverdue;

  /// No description provided for @triggerCritical.
  ///
  /// In en, this message translates to:
  /// **'Past hard deadline'**
  String get triggerCritical;

  /// No description provided for @escalationAndQuiet.
  ///
  /// In en, this message translates to:
  /// **'Urgency and quiet hours'**
  String get escalationAndQuiet;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get quietFrom;

  /// No description provided for @quietUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get quietUntil;

  /// No description provided for @escalateAfter.
  ///
  /// In en, this message translates to:
  /// **'Mark as urgent after days overdue'**
  String get escalateAfter;

  /// No description provided for @haDigestBody.
  ///
  /// In en, this message translates to:
  /// **'Sends a daily list of due chores to a Home Assistant webhook.'**
  String get haDigestBody;

  /// No description provided for @enableHaDigest.
  ///
  /// In en, this message translates to:
  /// **'Enable daily due digest'**
  String get enableHaDigest;

  /// No description provided for @haWebhookUrl.
  ///
  /// In en, this message translates to:
  /// **'Home Assistant webhook URL'**
  String get haWebhookUrl;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @fasterCheckins.
  ///
  /// In en, this message translates to:
  /// **'Faster check-ins'**
  String get fasterCheckins;

  /// No description provided for @showQuickComplete.
  ///
  /// In en, this message translates to:
  /// **'Show quick-complete buttons'**
  String get showQuickComplete;

  /// No description provided for @showQuickCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Adds a check button to each chore to complete it as yourself in one tap.'**
  String get showQuickCompleteBody;

  /// No description provided for @microCelebrations.
  ///
  /// In en, this message translates to:
  /// **'Micro-celebrations'**
  String get microCelebrations;

  /// No description provided for @microCelebrationsBody.
  ///
  /// In en, this message translates to:
  /// **'A warmer message and a short vibration after completing a chore.'**
  String get microCelebrationsBody;

  /// No description provided for @defaultFocus.
  ///
  /// In en, this message translates to:
  /// **'Default filter'**
  String get defaultFocus;

  /// No description provided for @defaultFocusBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the dashboard filter you want to start on.'**
  String get defaultFocusBody;

  /// No description provided for @addRoom.
  ///
  /// In en, this message translates to:
  /// **'Add room'**
  String get addRoom;

  /// No description provided for @editRoom.
  ///
  /// In en, this message translates to:
  /// **'Edit room'**
  String get editRoom;

  /// No description provided for @roomName.
  ///
  /// In en, this message translates to:
  /// **'Room name'**
  String get roomName;

  /// No description provided for @roomNameHint.
  ///
  /// In en, this message translates to:
  /// **'Kitchen, Toilet, Bedroom...'**
  String get roomNameHint;

  /// No description provided for @roomPicture.
  ///
  /// In en, this message translates to:
  /// **'Room icon'**
  String get roomPicture;

  /// No description provided for @duplicateRoom.
  ///
  /// In en, this message translates to:
  /// **'Duplicate room'**
  String get duplicateRoom;

  /// No description provided for @duplicateRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate room and chores'**
  String get duplicateRoomTitle;

  /// No description provided for @newRoomName.
  ///
  /// In en, this message translates to:
  /// **'New room name'**
  String get newRoomName;

  /// No description provided for @roomCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String roomCopyName(String name);

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @deleteRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete room?'**
  String get deleteRoomTitle;

  /// No description provided for @deleteRoomBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Its chores will stay, but no longer belong to a room.'**
  String deleteRoomBody(String name);

  /// No description provided for @suggestedChores.
  ///
  /// In en, this message translates to:
  /// **'Suggested chores'**
  String get suggestedChores;

  /// No description provided for @suggestedChoresFor.
  ///
  /// In en, this message translates to:
  /// **'Suggested chores for {name}'**
  String suggestedChoresFor(String name);

  /// No description provided for @addSelected.
  ///
  /// In en, this message translates to:
  /// **'Add selected'**
  String get addSelected;

  /// No description provided for @suggestionsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} chores added.'**
  String suggestionsAdded(int count);

  /// No description provided for @addChoreHere.
  ///
  /// In en, this message translates to:
  /// **'Add chore here'**
  String get addChoreHere;

  /// No description provided for @roomChoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No chores} =1{1 chore} other{{count} chores}}'**
  String roomChoreCount(int count);

  /// No description provided for @createFirstRoom.
  ///
  /// In en, this message translates to:
  /// **'Create your first room'**
  String get createFirstRoom;

  /// No description provided for @createFirstRoomBody.
  ///
  /// In en, this message translates to:
  /// **'Rooms let you focus on one zone at a time and suggest sensible chores.'**
  String get createFirstRoomBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Due chores'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for chores that need attention.'**
  String get reminderChannelDescription;

  /// No description provided for @reminderDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today: {title}'**
  String reminderDueToday(String title);

  /// No description provided for @reminderOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue: {title}'**
  String reminderOverdue(String title);

  /// No description provided for @reminderUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent: {title}'**
  String reminderUrgent(String title);

  /// No description provided for @reminderCritical.
  ///
  /// In en, this message translates to:
  /// **'Past deadline: {title}'**
  String reminderCritical(String title);

  /// No description provided for @reminderNeverCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not done yet: {title}'**
  String reminderNeverCompleted(String title);

  /// No description provided for @reminderAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assigned to: {name}'**
  String reminderAssignee(String name);

  /// No description provided for @installHeadline.
  ///
  /// In en, this message translates to:
  /// **'Put Household Chores on your home screen'**
  String get installHeadline;

  /// No description provided for @installIntro.
  ///
  /// In en, this message translates to:
  /// **'Install the web app from your browser, or download the Android app from your own server.'**
  String get installIntro;

  /// No description provided for @installOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open install page'**
  String get installOpenPage;

  /// No description provided for @installDownloadApk.
  ///
  /// In en, this message translates to:
  /// **'Download APK'**
  String get installDownloadApk;

  /// No description provided for @installWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Web app'**
  String get installWebTitle;

  /// No description provided for @installWebBody.
  ///
  /// In en, this message translates to:
  /// **'Open this page in your browser and tap Install, or choose Add to Home Screen in the browser menu.'**
  String get installWebBody;

  /// No description provided for @installApkTitle.
  ///
  /// In en, this message translates to:
  /// **'Android app'**
  String get installApkTitle;

  /// No description provided for @installApkBody.
  ///
  /// In en, this message translates to:
  /// **'Needed for reminders on Android. Your phone may ask you to allow installs from the browser.'**
  String get installApkBody;

  /// No description provided for @installIosTitle.
  ///
  /// In en, this message translates to:
  /// **'iPhone and iPad'**
  String get installIosTitle;

  /// No description provided for @installIosBody.
  ///
  /// In en, this message translates to:
  /// **'Open the install page in Safari, tap Share, then Add to Home Screen.'**
  String get installIosBody;

  /// No description provided for @installHttpsTitle.
  ///
  /// In en, this message translates to:
  /// **'HTTPS recommended'**
  String get installHttpsTitle;

  /// No description provided for @installHttpsBody.
  ///
  /// In en, this message translates to:
  /// **'Browsers only offer a real install button over HTTPS.'**
  String get installHttpsBody;

  /// No description provided for @libraryFloor.
  ///
  /// In en, this message translates to:
  /// **'Clean the floor'**
  String get libraryFloor;

  /// No description provided for @libraryFloorBody.
  ///
  /// In en, this message translates to:
  /// **'Vacuum, sweep, or mop as needed.'**
  String get libraryFloorBody;

  /// No description provided for @libraryWindows.
  ///
  /// In en, this message translates to:
  /// **'Clean windows'**
  String get libraryWindows;

  /// No description provided for @libraryWindowsBody.
  ///
  /// In en, this message translates to:
  /// **'Clean glass, sill, and fingerprints.'**
  String get libraryWindowsBody;

  /// No description provided for @libraryDust.
  ///
  /// In en, this message translates to:
  /// **'Dust surfaces'**
  String get libraryDust;

  /// No description provided for @libraryDustBody.
  ///
  /// In en, this message translates to:
  /// **'Shelves, lamps, ledges, and other surfaces.'**
  String get libraryDustBody;

  /// No description provided for @libraryTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty bin'**
  String get libraryTrash;

  /// No description provided for @libraryTrashBody.
  ///
  /// In en, this message translates to:
  /// **'Empty the bin and replace the liner.'**
  String get libraryTrashBody;

  /// No description provided for @libraryTidy.
  ///
  /// In en, this message translates to:
  /// **'Tidy up'**
  String get libraryTidy;

  /// No description provided for @libraryTidyBody.
  ///
  /// In en, this message translates to:
  /// **'Put things back where they belong.'**
  String get libraryTidyBody;

  /// No description provided for @libraryToilet.
  ///
  /// In en, this message translates to:
  /// **'Clean toilet'**
  String get libraryToilet;

  /// No description provided for @libraryToiletBody.
  ///
  /// In en, this message translates to:
  /// **'Bowl, seat, outside, and nearby floor.'**
  String get libraryToiletBody;

  /// No description provided for @librarySinkMirror.
  ///
  /// In en, this message translates to:
  /// **'Clean sink and mirror'**
  String get librarySinkMirror;

  /// No description provided for @librarySinkMirrorBody.
  ///
  /// In en, this message translates to:
  /// **'Sink, tap, mirror, and toothpaste spots.'**
  String get librarySinkMirrorBody;

  /// No description provided for @libraryCounters.
  ///
  /// In en, this message translates to:
  /// **'Wipe counters and stovetop'**
  String get libraryCounters;

  /// No description provided for @libraryCountersBody.
  ///
  /// In en, this message translates to:
  /// **'Clear crumbs and clean spills.'**
  String get libraryCountersBody;

  /// No description provided for @libraryFridge.
  ///
  /// In en, this message translates to:
  /// **'Clean the fridge'**
  String get libraryFridge;

  /// No description provided for @libraryFridgeBody.
  ///
  /// In en, this message translates to:
  /// **'Remove old food and wipe spills.'**
  String get libraryFridgeBody;

  /// No description provided for @libraryBedding.
  ///
  /// In en, this message translates to:
  /// **'Change bedding'**
  String get libraryBedding;

  /// No description provided for @libraryBeddingBody.
  ///
  /// In en, this message translates to:
  /// **'Sheets and pillowcases.'**
  String get libraryBeddingBody;

  /// No description provided for @libraryKitchenReset.
  ///
  /// In en, this message translates to:
  /// **'Tidy the kitchen'**
  String get libraryKitchenReset;

  /// No description provided for @libraryKitchenResetBody.
  ///
  /// In en, this message translates to:
  /// **'Clear counters, load dishes, wipe sink and stovetop.'**
  String get libraryKitchenResetBody;

  /// No description provided for @libraryBathroom.
  ///
  /// In en, this message translates to:
  /// **'Clean bathroom'**
  String get libraryBathroom;

  /// No description provided for @libraryBathroomBody.
  ///
  /// In en, this message translates to:
  /// **'Toilet, sink, mirror, and high-touch surfaces.'**
  String get libraryBathroomBody;

  /// No description provided for @libraryLaundry.
  ///
  /// In en, this message translates to:
  /// **'Do the laundry'**
  String get libraryLaundry;

  /// No description provided for @libraryLaundryBody.
  ///
  /// In en, this message translates to:
  /// **'Wash, dry, fold, and put away.'**
  String get libraryLaundryBody;

  /// No description provided for @libraryBins.
  ///
  /// In en, this message translates to:
  /// **'Take out bins and recycling'**
  String get libraryBins;

  /// No description provided for @libraryBinsBody.
  ///
  /// In en, this message translates to:
  /// **'Empty indoor bins and put containers outside.'**
  String get libraryBinsBody;

  /// No description provided for @libraryGuests.
  ///
  /// In en, this message translates to:
  /// **'Prepare for guests'**
  String get libraryGuests;

  /// No description provided for @libraryGuestsBody.
  ///
  /// In en, this message translates to:
  /// **'Tidy entry, bathroom, kitchen, and clutter.'**
  String get libraryGuestsBody;

  /// No description provided for @roomKindRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get roomKindRoom;

  /// No description provided for @roomKindKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get roomKindKitchen;

  /// No description provided for @roomKindBathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get roomKindBathroom;

  /// No description provided for @roomKindToilet.
  ///
  /// In en, this message translates to:
  /// **'Toilet'**
  String get roomKindToilet;

  /// No description provided for @roomKindBedroom.
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get roomKindBedroom;

  /// No description provided for @roomKindDressing.
  ///
  /// In en, this message translates to:
  /// **'Dressing room'**
  String get roomKindDressing;

  /// No description provided for @roomKindLiving.
  ///
  /// In en, this message translates to:
  /// **'Living room'**
  String get roomKindLiving;

  /// No description provided for @roomKindDining.
  ///
  /// In en, this message translates to:
  /// **'Dining room'**
  String get roomKindDining;

  /// No description provided for @roomKindHallway.
  ///
  /// In en, this message translates to:
  /// **'Hallway'**
  String get roomKindHallway;

  /// No description provided for @roomKindGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get roomKindGarden;

  /// No description provided for @roomKindLaundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get roomKindLaundry;

  /// No description provided for @roomKindUtility.
  ///
  /// In en, this message translates to:
  /// **'Utility room'**
  String get roomKindUtility;

  /// No description provided for @roomKindPantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get roomKindPantry;

  /// No description provided for @roomKindGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get roomKindGarage;

  /// No description provided for @roomKindOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get roomKindOffice;

  /// No description provided for @roomKindAttic.
  ///
  /// In en, this message translates to:
  /// **'Attic'**
  String get roomKindAttic;

  /// No description provided for @roomKindBasement.
  ///
  /// In en, this message translates to:
  /// **'Basement'**
  String get roomKindBasement;

  /// No description provided for @roomKindStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get roomKindStorage;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String everyDays(int count);

  /// No description provided for @everyWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String everyWeeks(int count);

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String everyMonths(int count);

  /// No description provided for @everyQuarters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every quarter} other{Every {count} quarters}}'**
  String everyQuarters(int count);

  /// No description provided for @everyYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every year} other{Every {count} years}}'**
  String everyYears(int count);

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @notToday.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get notToday;

  /// No description provided for @snoozeTitle.
  ///
  /// In en, this message translates to:
  /// **'When will you do it?'**
  String get snoozeTitle;

  /// No description provided for @snoozeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get snoozeTomorrow;

  /// No description provided for @snoozeWeekend.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get snoozeWeekend;

  /// No description provided for @snoozeNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get snoozeNextWeek;

  /// No description provided for @snoozePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get snoozePick;

  /// No description provided for @snoozeEnd.
  ///
  /// In en, this message translates to:
  /// **'Back to its normal day'**
  String get snoozeEnd;

  /// No description provided for @snoozedUntil.
  ///
  /// In en, this message translates to:
  /// **'Put off to {day}'**
  String snoozedUntil(String day);

  /// No description provided for @snoozeSaved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {day}.'**
  String snoozeSaved(String day);

  /// No description provided for @groupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get groupToday;

  /// No description provided for @groupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get groupThisWeek;

  /// No description provided for @groupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get groupLater;

  /// No description provided for @groupAnytime.
  ///
  /// In en, this message translates to:
  /// **'Anytime'**
  String get groupAnytime;

  /// No description provided for @allDoneToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today!'**
  String get allDoneToday;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search chores, rooms or people'**
  String get searchHint;

  /// No description provided for @oneOff.
  ///
  /// In en, this message translates to:
  /// **'One-off chore'**
  String get oneOff;

  /// No description provided for @oneOffBody.
  ///
  /// In en, this message translates to:
  /// **'Disappears from the list once it is done.'**
  String get oneOffBody;

  /// No description provided for @oneOffShort.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get oneOffShort;

  /// No description provided for @oneOffDate.
  ///
  /// In en, this message translates to:
  /// **'Do it on'**
  String get oneOffDate;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Remove date'**
  String get clearDate;

  /// No description provided for @takeTurns.
  ///
  /// In en, this message translates to:
  /// **'Take turns'**
  String get takeTurns;

  /// No description provided for @takeTurnsBody.
  ///
  /// In en, this message translates to:
  /// **'Choose two or more people in the order they take turns. After each completion it is the next person\'s turn.'**
  String get takeTurnsBody;

  /// No description provided for @whoseTurn.
  ///
  /// In en, this message translates to:
  /// **'Whose turn is it now'**
  String get whoseTurn;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It is sent once you are back online.'**
  String get savedOffline;

  /// No description provided for @pendingCompletions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 completion waiting to be sent.} other{{count} completions waiting to be sent.}}'**
  String pendingCompletions(int count);

  /// No description provided for @completionsRejected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 offline completion could not be saved, because the chore no longer exists.} other{{count} offline completions could not be saved, because the chores no longer exist.}}'**
  String completionsRejected(int count);

  /// No description provided for @photoNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Photos need a connection. Try again later, or complete it without photos.'**
  String get photoNeedsConnection;

  /// No description provided for @connectPhone.
  ///
  /// In en, this message translates to:
  /// **'Connect a phone'**
  String get connectPhone;

  /// No description provided for @connectPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Scan this code with the camera of the other phone. It opens a page to download the app and connect it to this server.'**
  String get connectPhoneBody;

  /// No description provided for @connectQuestion.
  ///
  /// In en, this message translates to:
  /// **'Connect to this server?'**
  String get connectQuestion;

  /// No description provided for @connectQuestionBody.
  ///
  /// In en, this message translates to:
  /// **'{url}\n\nOnly continue if you know this server. You will log in there with your household account.'**
  String connectQuestionBody(String url);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get tooManyAttempts;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String updateAvailable(String version);

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'Open the download when it is ready, then tap Update. You stay signed in.'**
  String get updateBody;

  /// No description provided for @updateDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownload;

  /// No description provided for @updateReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get updateReload;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the download. Go to {url} in your browser.'**
  String updateOpenFailed(String url);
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
      <String>['en', 'es', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
