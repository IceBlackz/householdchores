import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/home_assistant_settings.dart';
import '../../models/notification_settings.dart';
import '../../services/settings_service.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/error_text.dart';
import '../../widgets/settings_section.dart';
import '../../widgets/error_snack_bar.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  final _haWebhookController = TextEditingController();
  NotificationSettings _settings = const NotificationSettings();
  HomeAssistantSettings _homeAssistant = const HomeAssistantSettings();
  bool _isLoading = true;
  bool _isSaving = false;
  Object? _error;

  @override
  void dispose() {
    _haWebhookController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final service = context.read<SettingsService>();
      final settings = await service.fetchNotificationSettings();
      final homeAssistant = await service.fetchHomeAssistantSettings();
      if (mounted) {
        _haWebhookController.text = homeAssistant.webhookUrl;
        setState(() {
          _settings = settings;
          _homeAssistant = homeAssistant;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final service = context.read<SettingsService>();
      await service.saveNotificationSettings(_settings);
      await service.saveHomeAssistantSettings(_homeAssistant);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.settingsSaved)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(errorSnackBar(l10n.failedToSave(errorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickTime(
    String current,
    NotificationSettings Function(String time) apply,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeOfDay(current),
    );
    if (picked == null || !mounted) return;
    setState(() => _settings = apply(_formatTime(picked)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appSettings),
        actions: [
          TextButton(
            onPressed: _isLoading || _isSaving || _error != null ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorText(l10n, _error!), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _load, child: Text(l10n.retry)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SettingsSection(
                  title: l10n.mobileReminders,
                  subtitle: l10n.mobileRemindersBody,
                  children: [
                    SwitchListTile(
                      title: Text(l10n.enableMobileNotifications),
                      value: _settings.mobileNotificationsEnabled,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(
                          mobileNotificationsEnabled: value,
                        );
                      }),
                    ),
                    SwitchListTile(
                      title: Text(l10n.onlyNotifyAssigned),
                      value: _settings.notifyOnlyMine,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(notifyOnlyMine: value);
                      }),
                    ),
                    ListTile(
                      leading: const Icon(Icons.schedule),
                      title: Text(l10n.dailyReminderTime),
                      subtitle: Text(_settings.reminderTime),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickTime(
                        _settings.reminderTime,
                        (time) => _settings.copyWith(reminderTime: time),
                      ),
                    ),
                    SwitchListTile(
                      title: Text(l10n.showCompleteAction),
                      subtitle: Text(l10n.showCompleteActionBody),
                      value: _settings.actionButtonsEnabled,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(
                          actionButtonsEnabled: value,
                        );
                      }),
                    ),
                  ],
                ),
                SettingsSection(
                  title: l10n.reminderTriggers,
                  children: [
                    CheckboxListTile(
                      title: Text(l10n.dueToday),
                      value: _settings.includeDueToday,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(
                          includeDueToday: value ?? true,
                        );
                      }),
                    ),
                    CheckboxListTile(
                      title: Text(l10n.triggerOverdue),
                      value: _settings.includeOverdue,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(
                          includeOverdue: value ?? true,
                        );
                      }),
                    ),
                    CheckboxListTile(
                      title: Text(l10n.triggerCritical),
                      value: _settings.includeCritical,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(
                          includeCritical: value ?? true,
                        );
                      }),
                    ),
                  ],
                ),
                SettingsSection(
                  title: l10n.escalationAndQuiet,
                  children: [
                    SwitchListTile(
                      title: Text(l10n.quietHours),
                      value: _settings.quietHoursEnabled,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(
                          quietHoursEnabled: value,
                        );
                      }),
                    ),
                    if (_settings.quietHoursEnabled)
                      Row(
                        children: [
                          Expanded(
                            child: ListTile(
                              title: Text(l10n.quietFrom),
                              subtitle: Text(_settings.quietHoursStart),
                              onTap: () => _pickTime(
                                _settings.quietHoursStart,
                                (time) =>
                                    _settings.copyWith(quietHoursStart: time),
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListTile(
                              title: Text(l10n.quietUntil),
                              subtitle: Text(_settings.quietHoursEnd),
                              onTap: () => _pickTime(
                                _settings.quietHoursEnd,
                                (time) =>
                                    _settings.copyWith(quietHoursEnd: time),
                              ),
                            ),
                          ),
                        ],
                      ),
                    StepperControl(
                      label: l10n.escalateAfter,
                      value: _settings.escalationDays,
                      onChanged: (value) => setState(() {
                        _settings = _settings.copyWith(escalationDays: value);
                      }),
                    ),
                  ],
                ),
                SettingsSection(
                  title: 'Home Assistant',
                  subtitle: l10n.haDigestBody,
                  children: [
                    SwitchListTile(
                      title: Text(l10n.enableHaDigest),
                      value: _homeAssistant.dueDigestEnabled,
                      onChanged: (value) => setState(() {
                        _homeAssistant = _homeAssistant.copyWith(
                          dueDigestEnabled: value,
                        );
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: l10n.haWebhookUrl,
                          prefixIcon: const Icon(Icons.cloud_outlined),
                        ),
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        controller: _haWebhookController,
                        onChanged: (value) {
                          _homeAssistant = _homeAssistant.copyWith(
                            webhookUrl: value.trim(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  TimeOfDay _timeOfDay(String value) {
    final parts = value.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class StepperControl extends StatelessWidget {
  const StepperControl({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final control = SegmentedButton<int>(
      segments: const [
        ButtonSegment(value: 0, label: Text('0')),
        ButtonSegment(value: 1, label: Text('1')),
        ButtonSegment(value: 2, label: Text('2')),
        ButtonSegment(value: 3, label: Text('3')),
      ],
      selected: {value.clamp(0, 3)},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 8),
                control,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 12),
              control,
            ],
          );
        },
      ),
    );
  }
}
