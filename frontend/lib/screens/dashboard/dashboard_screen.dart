import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_preferences.dart';
import '../../models/chore.dart';
import '../../models/due_state.dart';
import '../../models/room.dart';
import '../../providers/chore_provider.dart';
import '../../providers/house_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/dashboard_preferences_service.dart';
import '../../services/auth_service.dart';
import '../../services/chore_service.dart';
import '../../services/notification_service.dart';
import '../../services/pocketbase_service.dart';
import '../../services/reminder_planner.dart';
import '../../services/settings_service.dart';
import '../../utils/calendar.dart';
import '../../utils/error_text.dart';
import '../../utils/labels.dart';
import '../../utils/room_icons.dart';
import '../../widgets/update_banner.dart';
import '../admin/app_settings_screen.dart';
import '../add_chore/add_chore_screen.dart';
import '../admin/user_management_screen.dart';
import '../configuration/configuration_screen.dart';
import '../complete_chore/complete_chore_screen.dart';
import '../history/chore_history_screen.dart';
import '../history/recent_history_screen.dart';
import '../install/install_guide_screen.dart';
import '../login/login_screen.dart';
import '../rooms/rooms_screen.dart';
import '../settings/dashboard_preferences_screen.dart';
import 'widgets/chore_list_tile.dart';
import 'widgets/snooze_sheet.dart';
import '../../widgets/error_snack_bar.dart';

enum _DashboardFilter { all, mine, attention, critical }

enum _DashboardMenuAction {
  manageUsers,
  appSettings,
  dashboardPreferences,
  history,
  rooms,
  configureHouses,
  language,
  help,
  install,
  logout,
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  _DashboardFilter _workloadFilter = _DashboardFilter.all;
  DashboardPreferences _dashboardPreferences = const DashboardPreferences();
  List<Room> _rooms = [];
  String? _activeRoomId;
  StreamSubscription<ReminderAction>? _notificationSubscription;
  late final ChoreProvider _choreProvider;
  final Set<String> _completing = {};
  final _searchController = TextEditingController();
  bool _isSearching = false;
  bool _showLater = false;
  int _syncedDataVersion = -1;
  bool _leaving = false;

  String get _userId => context.read<AuthService>().currentUserId ?? '';

  @override
  void initState() {
    super.initState();
    _choreProvider = context.read<ChoreProvider>();
    _choreProvider.addListener(_syncRemindersOnNewData);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    unawaited(_loadDashboardPreferences());
    // Show the last known list first, so a slow or missing connection never
    // leaves an empty screen.
    await _choreProvider.openOffline(_userId);
    if (!mounted || !await _checkSession()) return;
    // The menu depends on roles, which the refreshed session may have changed.
    setState(() {});

    _notificationSubscription = NotificationService.instance.actions.listen(
      _runReminderAction,
    );
    unawaited(_loadRooms());
    await _choreProvider.refresh(_userId);
    if (!mounted) return;
    await _completePendingNotificationAction();
    if (!mounted) return;
    try {
      await _choreProvider.initRealtime(_userId);
    } catch (_) {
      // Live updates are optional; pull to refresh still works.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_resume());
  }

  // The app can stay open for days, so renew the login and the due dates.
  Future<void> _resume() async {
    if (!await _checkSession()) return;
    await _choreProvider.refresh(_userId);
  }

  /// Returns false, and leaves for the login screen, when the login expired.
  Future<bool> _checkSession() async {
    if (_leaving) return false;
    final valid = await context.read<AuthService>().restoreSession();
    if (!mounted || _leaving) return false;
    if (valid) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.sessionExpired)),
    );
    _leave();
    return false;
  }

  /// Drops all data of this session and opens the right first screen.
  void _leave() {
    if (_leaving) return;
    _leaving = true;
    final l10n = AppLocalizations.of(context)!;
    unawaited(NotificationService.instance.cancelAll(l10n));
    _choreProvider.reset();
    final isLoggedIn = context.read<AuthService>().isLoggedIn;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) =>
            isLoggedIn ? const DashboardScreen() : const LoginScreen(),
      ),
      (_) => false,
    );
  }

  Future<void> _loadRooms() async {
    try {
      final rooms = await context.read<ChoreService>().fetchRooms();
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
        if (_activeRoomId != null &&
            !_rooms.any((room) => room.id == _activeRoomId)) {
          _activeRoomId = null;
        }
      });
    } catch (_) {
      // Room filters are helpful, but should never block the dashboard.
    }
  }

  Future<void> _loadDashboardPreferences() async {
    final preferences = await DashboardPreferencesService().load();
    if (!mounted) return;
    setState(() {
      _dashboardPreferences = preferences;
      _workloadFilter = _filterFromPreference(preferences.defaultFilter);
    });
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    _searchController.dispose();
    _choreProvider.removeListener(_syncRemindersOnNewData);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _refresh() => _choreProvider.refresh(_userId);

  void _syncRemindersOnNewData() {
    if (_leaving) return;
    // The server refused the login, for example after a password change.
    if (!context.read<AuthService>().isLoggedIn) {
      unawaited(_checkSession());
      return;
    }
    final rejected = _choreProvider.takeRejectedCompletions();
    if (rejected > 0) {
      _showError(AppLocalizations.of(context)!.completionsRejected(rejected));
    }
    if (_choreProvider.dataVersion == _syncedDataVersion) return;
    _syncedDataVersion = _choreProvider.dataVersion;
    // Rooms could not be loaded when the app was opened without a connection.
    if (_rooms.isEmpty && _choreProvider.error == null) unawaited(_loadRooms());
    unawaited(_syncMobileNotifications());
  }

  Future<void> _syncMobileNotifications() async {
    if (_userId.isEmpty || !_choreProvider.hasLoaded) return;
    final l10n = AppLocalizations.of(context)!;

    try {
      final settings = await context
          .read<SettingsService>()
          .fetchNotificationSettings();
      if (!mounted || _leaving) return;
      final reminders =
          ReminderPlanner(
            settings: settings,
            l10n: l10n,
            currentUserId: _userId,
          ).plan(
            chores: _choreProvider.chores,
            completions: _choreProvider.completions,
          );
      await NotificationService.instance.schedule(
        reminders,
        settings: settings,
        l10n: l10n,
      );
    } catch (e) {
      // Reminders should never block using the dashboard.
      debugPrint('Could not schedule reminders: $e');
    }
  }

  Future<void> _completePendingNotificationAction() async {
    try {
      await NotificationService.instance.initialize(
        AppLocalizations.of(context)!,
      );
    } catch (e) {
      debugPrint('Could not initialize notifications: $e');
    }
    if (!mounted) return;
    final action = NotificationService.instance.takePendingAction();
    if (action != null) await _runReminderAction(action);
  }

  Future<void> _runReminderAction(ReminderAction action) async {
    if (!mounted) return;
    final chore = _choreProvider.choreById(action.choreId);
    if (chore == null) return;
    switch (action.type) {
      case ReminderActionType.complete:
        await _quickCompleteChore(chore);
      case ReminderActionType.snooze:
        await _saveSnooze(chore, addDays(dateOnly(DateTime.now()), 1));
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(errorSnackBar(message));
  }

  void _logout() {
    context.read<AuthService>().logout();
    _leave();
  }

  Future<void> _openDashboardPreferences() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DashboardPreferencesScreen()),
    );
    await _loadDashboardPreferences();
  }

  Future<void> _quickCompleteChore(Chore chore) async {
    // Ignore a second tap while the first is still being saved.
    if (_userId.isEmpty || !_completing.add(chore.id)) return;
    setState(() {});
    final l10n = AppLocalizations.of(context)!;

    try {
      final result = await _choreProvider.completeChore(chore.id, _userId);
      if (mounted) _showCompletionSuccess(result);
    } catch (e) {
      _showError(l10n.failedToSubmit(errorText(l10n, e)));
    } finally {
      _completing.remove(chore.id);
      if (mounted) setState(() {});
    }
  }

  void _showCompletionSuccess(CompletionResult result) {
    final l10n = AppLocalizations.of(context)!;
    final celebrate = _dashboardPreferences.celebrationsEnabled;
    if (celebrate) HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.isQueued
                ? l10n.savedOffline
                : celebrate
                ? l10n.celebration1
                : l10n.taskCompleted,
          ),
          duration: const Duration(seconds: 6),
          persist: false,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => _undoCompletion(result.logId),
          ),
        ),
      );
  }

  Future<void> _undoCompletion(String logId) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      await _choreProvider.undoCompletion(logId, _userId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.completionUndone)));
    } catch (e) {
      _showError(errorText(l10n, e));
    }
  }

  Future<void> _openAddChore({Chore? chore}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddChoreScreen(chore: chore)),
    );
    if (saved == true && mounted) await _refresh();
  }

  Future<void> _openComplete(Chore chore) async {
    final result = await Navigator.of(context).push<CompletionResult>(
      MaterialPageRoute(builder: (_) => CompleteChoreScreen(chore: chore)),
    );
    if (result != null && mounted) _showCompletionSuccess(result);
  }

  Future<void> _snooze(Chore chore) async {
    final choice = await showSnoozeSheet(
      context,
      isSnoozed: _choreProvider.status(chore).state == DueState.snoozed,
    );
    if (choice != null && mounted) await _saveSnooze(chore, choice.day);
  }

  Future<void> _saveSnooze(Chore chore, DateTime? day) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _choreProvider.snoozeChore(chore.id, day, _userId);
      if (!mounted || day == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.snoozeSaved(dayLabel(context, day)))),
        );
    } catch (e) {
      _showError(l10n.failedToSave(errorText(l10n, e)));
    }
  }

  void _openHistory(Chore chore) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChoreHistoryScreen(chore: chore)),
    );
  }

  /// Houses can be switched, edited, or removed here, which changes the server
  /// or the login this dashboard belongs to.
  Future<void> _openHouses() async {
    final client = PocketBaseService().client;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ConfigurationScreen()),
    );
    if (mounted && !identical(client, PocketBaseService().client)) _leave();
  }

  _DashboardFilter _filterFromPreference(String filter) {
    switch (filter) {
      case DashboardPreferences.defaultFilterMine:
        return _DashboardFilter.mine;
      case DashboardPreferences.defaultFilterAttention:
        return _DashboardFilter.attention;
      case DashboardPreferences.defaultFilterCritical:
        return _DashboardFilter.critical;
      default:
        return _DashboardFilter.all;
    }
  }

  Future<void> _handleMenuAction(_DashboardMenuAction action) async {
    switch (action) {
      case _DashboardMenuAction.manageUsers:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const UserManagementScreen()));
      case _DashboardMenuAction.appSettings:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AppSettingsScreen()));
        if (mounted) await _syncMobileNotifications();
      case _DashboardMenuAction.dashboardPreferences:
        await _openDashboardPreferences();
      case _DashboardMenuAction.history:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const RecentHistoryScreen()));
      case _DashboardMenuAction.rooms:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const RoomsScreen()));
        if (!mounted) return;
        await _loadRooms();
        if (mounted) await _refresh();
      case _DashboardMenuAction.configureHouses:
        await _openHouses();
      case _DashboardMenuAction.language:
        await _showLanguagePicker();
      case _DashboardMenuAction.help:
        _showGettingStartedSheet();
      case _DashboardMenuAction.install:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const InstallGuideScreen()));
      case _DashboardMenuAction.logout:
        _logout();
    }
  }

  Future<void> _switchHouse(String houseId) async {
    final houseProvider = context.read<HouseProvider>();
    if (houseId == houseProvider.activeHouseId) return;

    await houseProvider.switchHouse(houseId);
    if (mounted) _leave();
  }

  Future<void> _confirmDelete(Chore chore) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteChore),
        content: Text(l10n.deleteConfirm(chore.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      try {
        await _choreProvider.deleteChore(chore.id, _userId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.choreDeleted)));
        }
      } catch (e) {
        _showError(l10n.failedToDelete(errorText(l10n, e)));
      }
    }
  }

  Future<void> _showLanguagePicker() async {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = context.read<LocaleProvider>();
    // An empty code stands for the device language.
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.selectLanguage),
        children: [
          RadioGroup<String>(
            groupValue: localeProvider.locale?.languageCode ?? '',
            onChanged: (code) => Navigator.of(ctx).pop(code),
            child: Column(
              children: [
                for (final (code, label) in [
                  ('', l10n.languageSystem),
                  ('en', l10n.languageEnglish),
                  ('nl', l10n.languageDutch),
                  ('es', l10n.languageSpanish),
                ])
                  RadioListTile<String>(value: code, title: Text(label)),
              ],
            ),
          ),
        ],
      ),
    );
    if (code == null) return;

    await (code.isEmpty
        ? localeProvider.clearLocale()
        : localeProvider.setLocale(Locale(code)));
    // Planned reminders contain translated text, so plan them again once the
    // new language is active.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) await _syncMobileNotifications();
  }

  void _showGettingStartedSheet() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(
              l10n.dashboardHelpTitle,
              style: Theme.of(
                ctx,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _GuideRow(
              icon: Icons.add_task,
              color: Colors.teal,
              title: l10n.gettingStartedAddChoreTitle,
              body: l10n.gettingStartedAddChoreBody,
            ),
            _GuideRow(
              icon: Icons.group,
              color: Colors.indigo,
              title: l10n.gettingStartedUsersTitle,
              body: l10n.gettingStartedUsersBody,
            ),
            _GuideRow(
              icon: Icons.done_all,
              color: Colors.green,
              title: l10n.gettingStartedCompleteTitle,
              body: l10n.gettingStartedCompleteBody,
            ),
            _GuideRow(
              icon: Icons.filter_alt,
              color: Colors.deepOrange,
              title: l10n.dashboardHelpFiltersTitle,
              body: l10n.dashboardHelpFiltersBody,
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesSearch(Chore chore) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    return [
      chore.title,
      chore.description,
      chore.room?.name ?? '',
      chore.activeAssignee?.displayName ?? '',
    ].any((text) => text.toLowerCase().contains(query));
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) _searchController.clear();
    });
  }

  bool _matchesFilters(Chore chore, String userId, bool isCleaner) {
    if (_activeRoomId != null && chore.room?.id != _activeRoomId) return false;
    if (!_matchesSearch(chore)) return false;
    final state = _choreProvider.status(chore).state;
    return switch (_workloadFilter) {
      _DashboardFilter.all => true,
      _DashboardFilter.mine => isCleaner || chore.activeAssigneeId == userId,
      _DashboardFilter.attention => state.needsAttention,
      _DashboardFilter.critical => state == DueState.critical,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ChoreProvider>();
    final houseProvider = context.watch<HouseProvider>();
    final authService = context.read<AuthService>();
    final currentUserId = authService.currentUserId ?? '';
    final isCleaner = authService.isCurrentUserCleaner;
    final chores = provider.chores;
    final visibleChores = chores
        .where((c) => _matchesFilters(c, currentUserId, isCleaner))
        .toList();
    // Paused chores are never due, so only the general filters include them.
    final outOfSeason =
        _workloadFilter == _DashboardFilter.all ||
            _workloadFilter == _DashboardFilter.mine
        ? provider.outOfSeasonChores
              .where((c) => _matchesFilters(c, currentUserId, isCleaner))
              .toList()
        : const <Chore>[];
    final hasChores =
        chores.isNotEmpty || provider.outOfSeasonChores.isNotEmpty;
    final assignedToMe = chores
        .where((c) => c.activeAssigneeId == currentUserId)
        .length;
    final needsAttention = chores
        .where((c) => provider.status(c).needsAttention)
        .length;
    final critical = chores
        .where((c) => provider.status(c).state == DueState.critical)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.householdChores),
        actions: [
          IconButton(
            tooltip: l10n.search,
            isSelected: _isSearching,
            icon: const Icon(Icons.search),
            selectedIcon: const Icon(Icons.search_off),
            onPressed: _toggleSearch,
          ),
          if (!isCleaner && houseProvider.houses.length > 1)
            PopupMenuButton<String>(
              tooltip: l10n.switchHouse,
              icon: const Icon(Icons.home_outlined),
              onSelected: (houseId) async {
                await _switchHouse(houseId);
              },
              itemBuilder: (_) => houseProvider.houses
                  .map(
                    (house) => PopupMenuItem(
                      value: house.id,
                      child: Row(
                        children: [
                          Icon(
                            Icons.home,
                            color: house.id == houseProvider.activeHouseId
                                ? Colors.teal
                                : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(house.name)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          PopupMenuButton<_DashboardMenuAction>(
            tooltip: l10n.appMenu,
            icon: const Icon(Icons.menu),
            onSelected: _handleMenuAction,
            itemBuilder: (_) => [
              if (authService.isCurrentUserAdmin)
                PopupMenuItem(
                  value: _DashboardMenuAction.manageUsers,
                  child: _MenuItem(
                    icon: Icons.manage_accounts,
                    label: l10n.manageUsers,
                  ),
                ),
              if (authService.isCurrentUserAdmin)
                PopupMenuItem(
                  value: _DashboardMenuAction.appSettings,
                  child: _MenuItem(icon: Icons.tune, label: l10n.appSettings),
                ),
              if (!isCleaner)
                PopupMenuItem(
                  value: _DashboardMenuAction.dashboardPreferences,
                  child: _MenuItem(
                    icon: Icons.dashboard_customize_outlined,
                    label: l10n.dashboardPreferences,
                  ),
                ),
              PopupMenuItem(
                value: _DashboardMenuAction.history,
                child: _MenuItem(icon: Icons.history, label: l10n.taskHistory),
              ),
              if (!isCleaner)
                PopupMenuItem(
                  value: _DashboardMenuAction.rooms,
                  child: _MenuItem(
                    icon: Icons.meeting_room_outlined,
                    label: l10n.roomsTitle,
                  ),
                ),
              if (!isCleaner)
                PopupMenuItem(
                  value: _DashboardMenuAction.configureHouses,
                  child: _MenuItem(
                    icon: Icons.home_work_outlined,
                    label: l10n.houseConfiguration,
                  ),
                ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _DashboardMenuAction.language,
                child: _MenuItem(
                  icon: Icons.language,
                  label: l10n.selectLanguage,
                ),
              ),
              PopupMenuItem(
                value: _DashboardMenuAction.help,
                child: _MenuItem(
                  icon: Icons.help_outline,
                  label: l10n.dashboardHelpTitle,
                ),
              ),
              PopupMenuItem(
                value: _DashboardMenuAction.install,
                child: _MenuItem(
                  icon: Icons.install_mobile,
                  label: l10n.installApp,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _DashboardMenuAction.logout,
                child: _MenuItem(icon: Icons.logout, label: l10n.logout),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: isCleaner
          ? null
          : FloatingActionButton(
              onPressed: _openAddChore,
              tooltip: l10n.addNewChore,
              child: const Icon(Icons.add),
            ),
      body: !provider.hasLoaded && provider.error == null
          ? const Center(child: CircularProgressIndicator())
          : !provider.hasLoaded
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 44),
                    const SizedBox(height: 12),
                    Text(
                      errorText(l10n, provider.error!),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _refresh, child: Text(l10n.retry)),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _DashboardHeader(
                      houseName: houseProvider.activeHouseName,
                      userName: authService.currentUserName,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: UpdateBanner(
                      serverUrl: houseProvider.activeHouseUrl,
                    ),
                  ),
                  if (provider.error != null || provider.pendingCount > 0)
                    SliverToBoxAdapter(
                      child: ListTile(
                        leading: const Icon(Icons.cloud_off),
                        title: Text(l10n.connectionProblem),
                        subtitle: provider.pendingCount == 0
                            ? null
                            : Text(
                                l10n.pendingCompletions(provider.pendingCount),
                              ),
                        trailing: TextButton(
                          onPressed: _refresh,
                          child: Text(l10n.retry),
                        ),
                      ),
                    ),
                  if (!hasChores)
                    SliverToBoxAdapter(
                      child: isCleaner
                          ? const _CleanerEmptyState()
                          : _EmptyDashboard(
                              isAdmin: authService.isCurrentUserAdmin,
                              onAddChore: _openAddChore,
                              onManageUsers: () => _handleMenuAction(
                                _DashboardMenuAction.manageUsers,
                              ),
                            ),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: _WorkloadFilterBar(
                        total: chores.length,
                        assignedToMe: assignedToMe,
                        needsAttention: needsAttention,
                        critical: critical,
                        selected:
                            isCleaner &&
                                _workloadFilter == _DashboardFilter.mine
                            ? _DashboardFilter.all
                            : _workloadFilter,
                        showMineFilter: !isCleaner,
                        onSelected: (filter) {
                          setState(() => _workloadFilter = filter);
                        },
                      ),
                    ),
                    if (_isSearching)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: l10n.searchHint,
                              prefixIcon: const Icon(Icons.search),
                              isDense: true,
                            ),
                          ),
                        ),
                      ),
                    if (!isCleaner)
                      SliverToBoxAdapter(
                        child: _RoomFilterBar(
                          rooms: _rooms,
                          activeRoomId: _activeRoomId,
                          onChanged: (roomId) {
                            setState(() => _activeRoomId = roomId);
                          },
                        ),
                      ),
                    if (visibleChores.isEmpty && outOfSeason.isEmpty)
                      const SliverToBoxAdapter(child: _FilteredEmptyState())
                    else
                      ..._buildGroups(visibleChores, currentUserId, isCleaner),
                    if (outOfSeason.isNotEmpty)
                      SliverToBoxAdapter(
                        child: ExpansionTile(
                          leading: const Icon(Icons.eco_outlined),
                          title: Text(
                            l10n.outOfSeasonTitle(outOfSeason.length),
                          ),
                          subtitle: Text(l10n.outOfSeasonBody),
                          shape: const Border(),
                          children: [
                            for (final chore in outOfSeason)
                              _buildTile(
                                chore,
                                currentUserId,
                                isCleaner,
                                outOfSeason: true,
                              ),
                          ],
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 88)),
                  ],
                ],
              ),
            ),
    );
  }

  List<Widget> _buildGroups(List<Chore> chores, String userId, bool isCleaner) {
    final l10n = AppLocalizations.of(context)!;
    final groups = <ChoreGroup, List<Chore>>{};
    for (final chore in chores) {
      groups
          .putIfAbsent(_choreProvider.status(chore).group(), () => [])
          .add(chore);
    }
    final isFiltered =
        _workloadFilter != _DashboardFilter.all ||
        _activeRoomId != null ||
        _searchController.text.trim().isNotEmpty;

    return [
      if (!isFiltered && !groups.containsKey(ChoreGroup.today))
        SliverToBoxAdapter(
          child: ListTile(
            leading: Icon(
              Icons.task_alt,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(l10n.allDoneToday),
          ),
        ),
      for (final group in ChoreGroup.values)
        if (groups[group] case final items?) ...[
          SliverToBoxAdapter(
            child: _GroupHeader(
              label: switch (group) {
                ChoreGroup.today => l10n.groupToday,
                ChoreGroup.thisWeek => l10n.groupThisWeek,
                ChoreGroup.later => l10n.groupLater,
                ChoreGroup.anytime => l10n.groupAnytime,
              },
              count: items.length,
              // Only the far future is folded away, and never while looking
              // for something.
              isExpanded: group == ChoreGroup.later && !isFiltered
                  ? _showLater
                  : null,
              onTap: () => setState(() => _showLater = !_showLater),
            ),
          ),
          if (group != ChoreGroup.later || isFiltered || _showLater)
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) =>
                  _buildTile(items[index], userId, isCleaner),
            ),
        ],
    ];
  }

  Widget _buildTile(
    Chore chore,
    String userId,
    bool isCleaner, {
    bool outOfSeason = false,
  }) {
    return ChoreListTile(
      key: ValueKey(chore.id),
      chore: chore,
      status: _choreProvider.status(chore),
      currentUserId: userId,
      outOfSeason: outOfSeason,
      isCompleting: _completing.contains(chore.id),
      onTap: () => _openComplete(chore),
      onQuickComplete:
          _dashboardPreferences.quickCompleteEnabled && !outOfSeason
          ? () => _quickCompleteChore(chore)
          : null,
      onSnooze: isCleaner || outOfSeason ? null : () => _snooze(chore),
      onEdit: isCleaner ? null : () => _openAddChore(chore: chore),
      onDelete: isCleaner ? null : () => _confirmDelete(chore),
      onHistory: isCleaner ? null : () => _openHistory(chore),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.count,
    required this.isExpanded,
    required this.onTap,
  });

  final String label;
  final int count;

  /// Null when the group cannot be folded.
  final bool? isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      expanded: isExpanded,
      button: isExpanded != null,
      child: InkWell(
        onTap: isExpanded == null ? null : onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            isExpanded == null ? 14 : 12,
            16,
            isExpanded == null ? 4 : 12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$label ($count)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (isExpanded != null)
                Icon(isExpanded! ? Icons.expand_less : Icons.expand_more),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Flexible(child: Text(label)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.houseName, required this.userName});

  final String houseName;
  final String? userName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final subtitle = userName == null
        ? l10n.dashboardSubtitleNoUser(houseName)
        : l10n.dashboardSubtitle(houseName, userName!);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade700, Colors.blueGrey.shade700],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_work_outlined, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.dashboardOverview,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkloadFilterBar extends StatelessWidget {
  const _WorkloadFilterBar({
    required this.total,
    required this.assignedToMe,
    required this.needsAttention,
    required this.critical,
    required this.selected,
    required this.showMineFilter,
    required this.onSelected,
  });

  final int total;
  final int assignedToMe;
  final int needsAttention;
  final int critical;
  final _DashboardFilter selected;
  final bool showMineFilter;
  final ValueChanged<_DashboardFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      _FilterButtonData(
        filter: _DashboardFilter.all,
        count: total,
        label: l10n.filterAll,
      ),
      if (showMineFilter)
        _FilterButtonData(
          filter: _DashboardFilter.mine,
          count: assignedToMe,
          label: l10n.filterMine,
        ),
      _FilterButtonData(
        filter: _DashboardFilter.attention,
        count: needsAttention,
        label: l10n.filterNeedsAttention,
        color: needsAttention > 0 ? Colors.orange : null,
      ),
      _FilterButtonData(
        filter: _DashboardFilter.critical,
        count: critical,
        label: l10n.filterCritical,
        color: critical > 0 ? Colors.red : null,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == items.length - 1 ? 0 : 6,
                ),
                child: _FilterButton(
                  data: items[index],
                  selected: selected == items[index].filter,
                  onSelected: onSelected,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterButtonData {
  const _FilterButtonData({
    required this.filter,
    required this.count,
    required this.label,
    this.color,
  });

  final _DashboardFilter filter;
  final int count;
  final String label;

  /// Accent for the count, when there is something to act on.
  final MaterialColor? color;
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.data,
    required this.selected,
    required this.onSelected,
  });

  final _FilterButtonData data;
  final bool selected;
  final ValueChanged<_DashboardFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = theme.brightness == Brightness.dark
        ? data.color?.shade300
        : data.color?.shade900;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onSelected(data.filter),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primaryContainer
                : colorScheme.surface,
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${data.count}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomFilterBar extends StatelessWidget {
  const _RoomFilterBar({
    required this.rooms,
    required this.activeRoomId,
    required this.onChanged,
  });

  final List<Room> rooms;
  final String? activeRoomId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (rooms.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              showCheckmark: false,
              avatar: const Icon(Icons.home_work_outlined, size: 16),
              label: Text(l10n.allRooms),
              selected: activeRoomId == null,
              onSelected: (_) => onChanged(null),
            ),
          ),
          ...rooms.map(
            (room) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                showCheckmark: false,
                avatar: Icon(iconForRoom(room), size: 16),
                label: Text(room.name),
                selected: activeRoomId == room.id,
                onSelected: (_) =>
                    onChanged(activeRoomId == room.id ? null : room.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard({
    required this.isAdmin,
    required this.onAddChore,
    required this.onManageUsers,
  });

  final bool isAdmin;
  final VoidCallback onAddChore;
  final VoidCallback onManageUsers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.checklist_rtl, size: 42, color: Colors.teal.shade700),
              const SizedBox(height: 12),
              Text(
                l10n.gettingStartedTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.gettingStartedBody),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onAddChore,
                    icon: const Icon(Icons.add_task),
                    label: Text(l10n.addFirstChore),
                  ),
                  if (isAdmin)
                    OutlinedButton.icon(
                      onPressed: onManageUsers,
                      icon: const Icon(Icons.group_add),
                      label: Text(l10n.manageUsers),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _GuideRow(
                icon: Icons.add_task,
                color: Colors.teal,
                title: l10n.gettingStartedAddChoreTitle,
                body: l10n.gettingStartedAddChoreBody,
              ),
              _GuideRow(
                icon: Icons.group,
                color: Colors.indigo,
                title: l10n.gettingStartedUsersTitle,
                body: l10n.gettingStartedUsersBody,
              ),
              _GuideRow(
                icon: Icons.done_all,
                color: Colors.green,
                title: l10n.gettingStartedCompleteTitle,
                body: l10n.gettingStartedCompleteBody,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final MaterialColor color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDarkTheme
                  ? color.shade900.withValues(alpha: 0.34)
                  : color.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: isDarkTheme ? color.shade200 : color.shade700,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  const _FilteredEmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
      child: Column(
        children: [
          Icon(Icons.task_alt, size: 44, color: Colors.green.shade700),
          const SizedBox(height: 12),
          Text(
            l10n.noFilteredChoresTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.noFilteredChoresBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _CleanerEmptyState extends StatelessWidget {
  const _CleanerEmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
      child: Column(
        children: [
          Icon(
            Icons.cleaning_services_outlined,
            size: 44,
            color: Colors.teal.shade700,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noCleanerTasksTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.noCleanerTasksBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
