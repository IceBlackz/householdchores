import 'package:material_ui/material_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_preferences.dart';
import '../../services/dashboard_preferences_service.dart';
import '../../widgets/appearance_settings_section.dart';
import '../../widgets/settings_section.dart';

/// Preferences of this device. Every change is saved immediately.
class DashboardPreferencesScreen extends StatefulWidget {
  const DashboardPreferencesScreen({super.key});

  @override
  State<DashboardPreferencesScreen> createState() =>
      _DashboardPreferencesScreenState();
}

class _DashboardPreferencesScreenState
    extends State<DashboardPreferencesScreen> {
  final _service = DashboardPreferencesService();
  DashboardPreferences? _preferences;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await _service.load();
    if (mounted) setState(() => _preferences = preferences);
  }

  void _update(DashboardPreferences preferences) {
    setState(() => _preferences = preferences);
    _service.save(preferences);
  }

  String _filterLabel(AppLocalizations l10n, String filter) => switch (filter) {
    DashboardPreferences.defaultFilterMine => l10n.filterMine,
    DashboardPreferences.defaultFilterAttention => l10n.filterNeedsAttention,
    DashboardPreferences.defaultFilterCritical => l10n.filterCritical,
    _ => l10n.filterAll,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preferences = _preferences;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.dashboardPreferences)),
      body: preferences == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const AppearanceSettingsSection(),
                SettingsSection(
                  title: l10n.fasterCheckins,
                  children: [
                    SwitchListTile(
                      title: Text(l10n.showQuickComplete),
                      subtitle: Text(l10n.showQuickCompleteBody),
                      value: preferences.quickCompleteEnabled,
                      onChanged: (value) => _update(
                        preferences.copyWith(quickCompleteEnabled: value),
                      ),
                    ),
                    SwitchListTile(
                      title: Text(l10n.microCelebrations),
                      subtitle: Text(l10n.microCelebrationsBody),
                      value: preferences.celebrationsEnabled,
                      onChanged: (value) => _update(
                        preferences.copyWith(celebrationsEnabled: value),
                      ),
                    ),
                  ],
                ),
                SettingsSection(
                  title: l10n.defaultFocus,
                  subtitle: l10n.defaultFocusBody,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final filter
                              in DashboardPreferences.defaultFilters)
                            ChoiceChip(
                              label: Text(_filterLabel(l10n, filter)),
                              selected: preferences.defaultFilter == filter,
                              onSelected: (_) => _update(
                                preferences.copyWith(defaultFilter: filter),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
