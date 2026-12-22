// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String welcomeBack(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String get incorrectCredentials =>
      'Incorrect email or password. Please try again.';

  @override
  String get cannotConnect =>
      'Cannot connect to the server. Check your network.';

  @override
  String loginFailed(String error) {
    return 'Login failed: $error';
  }

  @override
  String get householdLogin => 'Household Login';

  @override
  String get householdChores => 'Household Chores';

  @override
  String get addNewChore => 'Add New Chore';

  @override
  String get editChore => 'Edit Chore';

  @override
  String get saveChore => 'Save Chore';

  @override
  String get updateChore => 'Update Chore';

  @override
  String get choreAdded => 'Chore added!';

  @override
  String get choreUpdated => 'Chore updated!';

  @override
  String failedToSave(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get choreTitle => 'Chore Title (e.g. Clean Toilet)';

  @override
  String get titleRequired => 'Please enter a title';

  @override
  String get description => 'Description (Optional)';

  @override
  String get defaultAssignee => 'Default Assignee';

  @override
  String get unassignedAnyone => 'Unassigned (Anyone)';

  @override
  String get oneTimeOverride => 'One-Time Override (This cycle only)';

  @override
  String get noneUseDefault => 'None (Use Default)';

  @override
  String get desiredInterval => 'Repeat every';

  @override
  String get unitLabel => 'Unit';

  @override
  String get maxDeadline => 'Deadline';

  @override
  String get season => 'Season';

  @override
  String get seasonOverrides => 'Season-Specific Overrides';

  @override
  String get seasonOverridesSubtitle =>
      'Override interval per season (0 = use default)';

  @override
  String get spring => 'Spring';

  @override
  String get summer => 'Summer';

  @override
  String get autumn => 'Autumn';

  @override
  String get winter => 'Winter';

  @override
  String get seasonFieldHint => '0 = use default';

  @override
  String get intervalDays => 'Days';

  @override
  String get intervalWeeks => 'Weeks';

  @override
  String get intervalMonths => 'Months';

  @override
  String get intervalQuarters => 'Quarters';

  @override
  String get intervalYears => 'Years';

  @override
  String completeChore(String title) {
    return 'Complete: $title';
  }

  @override
  String get markingTaskAsDone =>
      'Marking this task as done! Feel free to add proof.';

  @override
  String get attachBeforePhoto => 'Attach \"Before\" Photo';

  @override
  String get beforePhotoSelected => 'Before Photo Selected!';

  @override
  String get attachAfterPhoto => 'Attach \"After\" Photo';

  @override
  String get afterPhotoSelected => 'After Photo Selected!';

  @override
  String get notes => 'Notes (Optional)';

  @override
  String get notesHint => 'e.g. Ran out of soap!';

  @override
  String get submitCompletion => 'Submit Completion';

  @override
  String failedToSubmit(String error) {
    return 'Failed to submit: $error';
  }

  @override
  String get taskCompleted => 'Awesome! Task completed.';

  @override
  String get retry => 'Retry';

  @override
  String get deleteChore => 'Delete Chore';

  @override
  String deleteConfirm(String title) {
    return 'Delete \"$title\"? This cannot be undone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get choreDeleted => 'Chore deleted.';

  @override
  String failedToDelete(String error) {
    return 'Failed to delete: $error';
  }

  @override
  String history(String title) {
    return 'History: $title';
  }

  @override
  String get noHistoryYet => 'No completions recorded yet.';

  @override
  String failedToLoadHistory(String error) {
    return 'Failed to load history: $error';
  }

  @override
  String get unknownUser => 'Unknown';

  @override
  String covering(String name) {
    return '$name (Covering)';
  }

  @override
  String get neverCompleted => 'Never completed';

  @override
  String overdue(int days) {
    return '${days}d overdue';
  }

  @override
  String get dueToday => 'Due today';

  @override
  String dueInDays(int days) {
    return 'In ${days}d';
  }

  @override
  String get viewHistory => 'View history';

  @override
  String get editChoreTooltip => 'Edit chore';

  @override
  String get deleteChoreTooltip => 'Delete chore';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageDutch => 'Nederlands';

  @override
  String get languageSpanish => 'Español';

  @override
  String get houseConfiguration => 'House Configuration';

  @override
  String get houseName => 'House Name';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get activeHouse => 'Active House';

  @override
  String get houseAdded => 'House added!';

  @override
  String get houseUpdated => 'House updated!';

  @override
  String get houseDeleted => 'House deleted.';

  @override
  String get deleteHouse => 'Delete House';

  @override
  String deleteHouseConfirm(Object name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String deleteHouseFailed(Object error) {
    return 'Failed to delete house: $error';
  }

  @override
  String saveFailed(Object error) {
    return 'Failed to save: $error';
  }

  @override
  String get edit => 'Edit';

  @override
  String get enterHouseNameHint => 'e.g. Home, Office, Grandma\'s';

  @override
  String get enterServerUrlHint => 'e.g. http://127.0.0.1:9010';

  @override
  String get invalidUrlError => 'Please enter a valid URL';

  @override
  String get requiredField => 'This field is required';

  @override
  String pastDeadline(int days) {
    return '${days}d past deadline';
  }

  @override
  String get appVersionLabel => 'App v';

  @override
  String get versionWarningTitle => 'Version Warning';

  @override
  String get versionEndpointNotFound =>
      'This server does not report its version. It may be outdated. Continue anyway?';

  @override
  String get versionCheckFailed =>
      'Could not verify server version. Continue anyway?';

  @override
  String get continueAnyway => 'Continue anyway';

  @override
  String get appTooOld => 'App needs updating';

  @override
  String appTooOldDetail(String appVersion, String serverVersion) {
    return 'Your app (v$appVersion) is too old for this server (v$serverVersion). Please update the app.';
  }

  @override
  String get serverTooOld => 'Server needs updating';

  @override
  String serverTooOldDetail(String serverVersion, String appVersion) {
    return 'Your server (v$serverVersion) is too old for this app (v$appVersion). Please update the server.';
  }

  @override
  String get save => 'Save';

  @override
  String get manageUsers => 'Manage Users';

  @override
  String get addUser => 'Add User';

  @override
  String get editUser => 'Edit User';

  @override
  String get deleteUser => 'Delete User';

  @override
  String deleteUserConfirm(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get userDeleted => 'User deleted.';

  @override
  String get userAdded => 'User added!';

  @override
  String get userUpdated => 'User updated!';

  @override
  String get adminBadge => 'Admin';

  @override
  String get adminBadgeSubtitle => 'Can manage users and settings';

  @override
  String get userName => 'Name';

  @override
  String get newPassword => 'New Password';

  @override
  String get passwordConfirm => 'Confirm Password';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordTooShort => 'Use at least 10 characters';

  @override
  String get cannotDeleteSelf => 'You cannot delete your own account';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get youLabel => 'you';

  @override
  String get dashboardOverview => 'Today at home';

  @override
  String dashboardSubtitle(String houseName, String userName) {
    return '$houseName is active. Signed in as $userName.';
  }

  @override
  String dashboardSubtitleNoUser(String houseName) {
    return '$houseName is active.';
  }

  @override
  String get assignedToMe => 'Assigned to me';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get critical => 'Critical';

  @override
  String get filterAll => 'All';

  @override
  String get filterMine => 'Mine';

  @override
  String get filterNeedsAttention => 'Attention';

  @override
  String get filterCritical => 'Critical';

  @override
  String get gettingStartedTitle => 'Start with your first routine';

  @override
  String get gettingStartedBody =>
      'Add a chore, choose how often it should happen, and assign it to someone. Once it is completed, the dashboard automatically schedules the next due date.';

  @override
  String get addFirstChore => 'Add first chore';

  @override
  String get gettingStartedAddChoreTitle => 'Create practical chores';

  @override
  String get gettingStartedAddChoreBody =>
      'Use clear names, normal intervals, hard deadlines, and optional seasonal overrides for jobs that change through the year.';

  @override
  String get gettingStartedUsersTitle => 'Add household members';

  @override
  String get gettingStartedUsersBody =>
      'Admins can add users, set admins, and assign recurring ownership so everyone sees what belongs to them.';

  @override
  String get gettingStartedCompleteTitle => 'Tap a chore to complete it';

  @override
  String get gettingStartedCompleteBody =>
      'You can mark a chore done, add notes or photos, and complete it on behalf of someone else when needed.';

  @override
  String get dashboardHelpTitle => 'How this dashboard works';

  @override
  String get dashboardHelpFiltersTitle => 'Use filters to focus';

  @override
  String get dashboardHelpFiltersBody =>
      'Mine shows your assigned work, Attention shows due or overdue chores, and Critical shows chores past the hard deadline.';

  @override
  String get noFilteredChoresTitle => 'Nothing in this view';

  @override
  String get noFilteredChoresBody =>
      'Try another filter or season, or enjoy the rare peace of an empty list.';

  @override
  String get completedBy => 'Completed by';

  @override
  String get complete => 'Complete';

  @override
  String get undo => 'Undo';

  @override
  String get completionUndone => 'Completion undone.';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get noPermission => 'You do not have permission to do this.';

  @override
  String get photoTooLarge => 'The photo is too large for the server.';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get connectionProblem =>
      'Could not refresh. Showing the last known list.';

  @override
  String get quickComplete => 'Quick complete';

  @override
  String get taskActions => 'Chore actions';

  @override
  String get cleaner => 'Cleaner';

  @override
  String get cleanerSubtitle =>
      'Can only view and complete chores marked for cleaners';

  @override
  String get allSeasonsOption => 'All year';

  @override
  String outOfSeasonTitle(int count) {
    return 'Out of season ($count)';
  }

  @override
  String get outOfSeasonBody => 'These chores return when their season starts.';

  @override
  String get outOfSeasonHint =>
      'This chore is paused until the chosen season starts. You can find it at the bottom of the dashboard.';

  @override
  String get appMenu => 'App menu';

  @override
  String get appSettings => 'App settings';

  @override
  String get dashboardPreferences => 'Dashboard preferences';

  @override
  String get taskHistory => 'Chore history';

  @override
  String get roomsTitle => 'Rooms and focus zones';

  @override
  String get installApp => 'Install or connect a phone';

  @override
  String get allRooms => 'All rooms';

  @override
  String get noCleanerTasksTitle => 'No cleaner chores yet';

  @override
  String get noCleanerTasksBody =>
      'A household member can add chores to this list by switching on the cleaner option for a chore.';

  @override
  String get celebration1 => 'Nice work. One chore less!';

  @override
  String get templateTitle => 'Start from a template';

  @override
  String get templateLabel => 'Common chores';

  @override
  String get showInCleanerList => 'Show in cleaner list';

  @override
  String get showInCleanerListBody =>
      'Cleaner users can view and complete this chore.';

  @override
  String get noRoomsYet =>
      'No rooms yet. You can add rooms from the app menu later.';

  @override
  String get assignToRooms => 'Assign to rooms';

  @override
  String get assignToRoomsEdit =>
      'Selecting multiple rooms updates this chore and creates independent copies for the extra rooms.';

  @override
  String get assignToRoomsNew =>
      'Selecting multiple rooms creates an independent chore for each room.';

  @override
  String get noRoom => 'No room';

  @override
  String get invalidNumber => 'Enter 1 or more';

  @override
  String get deadlineBeforeInterval => 'Must be at least the interval';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get before => 'Before';

  @override
  String get after => 'After';

  @override
  String get noCompletedTasks => 'No completed chores yet.';

  @override
  String get deletedTask => 'Deleted chore';

  @override
  String completedByLine(String date, String name) {
    return '$date by $name';
  }

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String get connectTitle => 'Connect to your household server';

  @override
  String get connectBody =>
      'Enter the address of your server once. Ask the person who set it up if you are not sure.';

  @override
  String get connectButton => 'Set server address';

  @override
  String get switchHouse => 'Switch house';

  @override
  String get addHouse => 'Add house';

  @override
  String get editHouse => 'Edit house';

  @override
  String get housesHint => 'Tap a house to make it active.';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get serverNotVerifiedTitle => 'Server not found';

  @override
  String get serverNotVerified =>
      'No Household Chores server answered at this address. Check the address and port, and that this device is on the same network.';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get mobileReminders => 'Mobile reminders';

  @override
  String get mobileRemindersBody =>
      'Reminders are planned on each phone, up to 30 days ahead. Opening the app keeps them up to date.';

  @override
  String get enableMobileNotifications => 'Enable mobile notifications';

  @override
  String get onlyNotifyAssigned => 'Only notify the assigned person';

  @override
  String get dailyReminderTime => 'Daily reminder time';

  @override
  String get showCompleteAction => 'Show Complete button';

  @override
  String get showCompleteActionBody =>
      'Complete a chore straight from its notification.';

  @override
  String get reminderTriggers => 'What should trigger reminders';

  @override
  String get triggerOverdue => 'Overdue or never completed';

  @override
  String get triggerCritical => 'Past hard deadline';

  @override
  String get escalationAndQuiet => 'Urgency and quiet hours';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietFrom => 'From';

  @override
  String get quietUntil => 'Until';

  @override
  String get escalateAfter => 'Mark as urgent after days overdue';

  @override
  String get haDigestBody =>
      'Sends a daily list of due chores to a Home Assistant webhook.';

  @override
  String get enableHaDigest => 'Enable daily due digest';

  @override
  String get haWebhookUrl => 'Home Assistant webhook URL';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get fasterCheckins => 'Faster check-ins';

  @override
  String get showQuickComplete => 'Show quick-complete buttons';

  @override
  String get showQuickCompleteBody =>
      'Adds a check button to each chore to complete it as yourself in one tap.';

  @override
  String get microCelebrations => 'Micro-celebrations';

  @override
  String get microCelebrationsBody =>
      'A warmer message and a short vibration after completing a chore.';

  @override
  String get defaultFocus => 'Default filter';

  @override
  String get defaultFocusBody =>
      'Choose the dashboard filter you want to start on.';

  @override
  String get addRoom => 'Add room';

  @override
  String get editRoom => 'Edit room';

  @override
  String get roomName => 'Room name';

  @override
  String get roomNameHint => 'Kitchen, Toilet, Bedroom...';

  @override
  String get roomPicture => 'Room icon';

  @override
  String get duplicateRoom => 'Duplicate room';

  @override
  String get duplicateRoomTitle => 'Duplicate room and chores';

  @override
  String get newRoomName => 'New room name';

  @override
  String roomCopyName(String name) {
    return '$name copy';
  }

  @override
  String get duplicate => 'Duplicate';

  @override
  String get deleteRoomTitle => 'Delete room?';

  @override
  String deleteRoomBody(String name) {
    return 'Delete $name? Its chores will stay, but no longer belong to a room.';
  }

  @override
  String get suggestedChores => 'Suggested chores';

  @override
  String suggestedChoresFor(String name) {
    return 'Suggested chores for $name';
  }

  @override
  String get addSelected => 'Add selected';

  @override
  String suggestionsAdded(int count) {
    return '$count chores added.';
  }

  @override
  String get addChoreHere => 'Add chore here';

  @override
  String roomChoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chores',
      one: '1 chore',
      zero: 'No chores',
    );
    return '$_temp0';
  }

  @override
  String get createFirstRoom => 'Create your first room';

  @override
  String get createFirstRoomBody =>
      'Rooms let you focus on one zone at a time and suggest sensible chores.';

  @override
  String get reminderChannelName => 'Due chores';

  @override
  String get reminderChannelDescription =>
      'Reminders for chores that need attention.';

  @override
  String reminderDueToday(String title) {
    return 'Due today: $title';
  }

  @override
  String reminderOverdue(String title) {
    return 'Overdue: $title';
  }

  @override
  String reminderUrgent(String title) {
    return 'Urgent: $title';
  }

  @override
  String reminderCritical(String title) {
    return 'Past deadline: $title';
  }

  @override
  String reminderNeverCompleted(String title) {
    return 'Not done yet: $title';
  }

  @override
  String reminderAssignee(String name) {
    return 'Assigned to: $name';
  }

  @override
  String get installHeadline => 'Put Household Chores on your home screen';

  @override
  String get installIntro =>
      'Install the web app from your browser, or download the Android app from your own server.';

  @override
  String get installOpenPage => 'Open install page';

  @override
  String get installDownloadApk => 'Download APK';

  @override
  String get installWebTitle => 'Web app';

  @override
  String get installWebBody =>
      'Open this page in your browser and tap Install, or choose Add to Home Screen in the browser menu.';

  @override
  String get installApkTitle => 'Android app';

  @override
  String get installApkBody =>
      'Needed for reminders on Android. Your phone may ask you to allow installs from the browser.';

  @override
  String get installIosTitle => 'iPhone and iPad';

  @override
  String get installIosBody =>
      'Open the install page in Safari, tap Share, then Add to Home Screen.';

  @override
  String get installHttpsTitle => 'HTTPS recommended';

  @override
  String get installHttpsBody =>
      'Browsers only offer a real install button over HTTPS.';

  @override
  String get libraryFloor => 'Clean the floor';

  @override
  String get libraryFloorBody => 'Vacuum, sweep, or mop as needed.';

  @override
  String get libraryWindows => 'Clean windows';

  @override
  String get libraryWindowsBody => 'Clean glass, sill, and fingerprints.';

  @override
  String get libraryDust => 'Dust surfaces';

  @override
  String get libraryDustBody => 'Shelves, lamps, ledges, and other surfaces.';

  @override
  String get libraryTrash => 'Empty bin';

  @override
  String get libraryTrashBody => 'Empty the bin and replace the liner.';

  @override
  String get libraryTidy => 'Tidy up';

  @override
  String get libraryTidyBody => 'Put things back where they belong.';

  @override
  String get libraryToilet => 'Clean toilet';

  @override
  String get libraryToiletBody => 'Bowl, seat, outside, and nearby floor.';

  @override
  String get librarySinkMirror => 'Clean sink and mirror';

  @override
  String get librarySinkMirrorBody =>
      'Sink, tap, mirror, and toothpaste spots.';

  @override
  String get libraryCounters => 'Wipe counters and stovetop';

  @override
  String get libraryCountersBody => 'Clear crumbs and clean spills.';

  @override
  String get libraryFridge => 'Clean the fridge';

  @override
  String get libraryFridgeBody => 'Remove old food and wipe spills.';

  @override
  String get libraryBedding => 'Change bedding';

  @override
  String get libraryBeddingBody => 'Sheets and pillowcases.';

  @override
  String get libraryKitchenReset => 'Tidy the kitchen';

  @override
  String get libraryKitchenResetBody =>
      'Clear counters, load dishes, wipe sink and stovetop.';

  @override
  String get libraryBathroom => 'Clean bathroom';

  @override
  String get libraryBathroomBody =>
      'Toilet, sink, mirror, and high-touch surfaces.';

  @override
  String get libraryLaundry => 'Do the laundry';

  @override
  String get libraryLaundryBody => 'Wash, dry, fold, and put away.';

  @override
  String get libraryBins => 'Take out bins and recycling';

  @override
  String get libraryBinsBody => 'Empty indoor bins and put containers outside.';

  @override
  String get libraryGuests => 'Prepare for guests';

  @override
  String get libraryGuestsBody => 'Tidy entry, bathroom, kitchen, and clutter.';

  @override
  String get roomKindRoom => 'Room';

  @override
  String get roomKindKitchen => 'Kitchen';

  @override
  String get roomKindBathroom => 'Bathroom';

  @override
  String get roomKindToilet => 'Toilet';

  @override
  String get roomKindBedroom => 'Bedroom';

  @override
  String get roomKindDressing => 'Dressing room';

  @override
  String get roomKindLiving => 'Living room';

  @override
  String get roomKindDining => 'Dining room';

  @override
  String get roomKindHallway => 'Hallway';

  @override
  String get roomKindGarden => 'Garden';

  @override
  String get roomKindLaundry => 'Laundry';

  @override
  String get roomKindUtility => 'Utility room';

  @override
  String get roomKindPantry => 'Pantry';

  @override
  String get roomKindGarage => 'Garage';

  @override
  String get roomKindOffice => 'Office';

  @override
  String get roomKindAttic => 'Attic';

  @override
  String get roomKindBasement => 'Basement';

  @override
  String get roomKindStorage => 'Storage';

  @override
  String everyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String everyQuarters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count quarters',
      one: 'Every quarter',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String get languageSystem => 'Device language';

  @override
  String get notToday => 'Not today';

  @override
  String get snoozeTitle => 'When will you do it?';

  @override
  String get snoozeTomorrow => 'Tomorrow';

  @override
  String get snoozeWeekend => 'Saturday';

  @override
  String get snoozeNextWeek => 'Monday';

  @override
  String get snoozePick => 'Pick a day';

  @override
  String get snoozeEnd => 'Back to its normal day';

  @override
  String snoozedUntil(String day) {
    return 'Put off to $day';
  }

  @override
  String snoozeSaved(String day) {
    return 'Moved to $day.';
  }

  @override
  String get groupToday => 'Today';

  @override
  String get groupThisWeek => 'This week';

  @override
  String get groupLater => 'Later';

  @override
  String get groupAnytime => 'Anytime';

  @override
  String get allDoneToday => 'All done for today!';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search chores, rooms or people';

  @override
  String get oneOff => 'One-off chore';

  @override
  String get oneOffBody => 'Disappears from the list once it is done.';

  @override
  String get oneOffShort => 'Once';

  @override
  String get oneOffDate => 'Do it on';

  @override
  String get noDate => 'No date';

  @override
  String get clearDate => 'Remove date';

  @override
  String get takeTurns => 'Take turns';

  @override
  String get takeTurnsBody =>
      'Choose two or more people in the order they take turns. After each completion it is the next person\'s turn.';

  @override
  String get whoseTurn => 'Whose turn is it now';

  @override
  String get savedOffline =>
      'Saved on this device. It is sent once you are back online.';

  @override
  String pendingCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completions waiting to be sent.',
      one: '1 completion waiting to be sent.',
    );
    return '$_temp0';
  }

  @override
  String completionsRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count offline completions could not be saved, because the chores no longer exist.',
      one:
          '1 offline completion could not be saved, because the chore no longer exists.',
    );
    return '$_temp0';
  }

  @override
  String get photoNeedsConnection =>
      'Photos need a connection. Try again later, or complete it without photos.';

  @override
  String get connectPhone => 'Connect a phone';

  @override
  String get connectPhoneBody =>
      'Scan this code with the camera of the other phone. It opens a page to download the app and connect it to this server.';

  @override
  String get connectQuestion => 'Connect to this server?';

  @override
  String connectQuestionBody(String url) {
    return '$url\n\nOnly continue if you know this server. You will log in there with your household account.';
  }

  @override
  String get connect => 'Connect';

  @override
  String get tooManyAttempts =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String get updateBody =>
      'Open the download when it is ready, then tap Update. You stay signed in.';

  @override
  String get updateDownload => 'Download';

  @override
  String get updateReload => 'Reload';

  @override
  String get updateLater => 'Later';

  @override
  String updateOpenFailed(String url) {
    return 'Could not open the download. Go to $url in your browser.';
  }
}
