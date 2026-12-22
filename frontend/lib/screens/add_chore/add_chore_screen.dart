import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../models/app_user.dart';
import '../../models/chore.dart';
import '../../models/chore_presets.dart';
import '../../models/room.dart';
import '../../providers/chore_provider.dart';
import '../../services/chore_service.dart';
import '../../utils/error_text.dart';
import '../../utils/labels.dart';

class AddChoreScreen extends StatefulWidget {
  const AddChoreScreen({super.key, this.chore, this.initialRoomId});

  /// If provided, the screen operates in edit mode.
  final Chore? chore;
  final String? initialRoomId;

  @override
  State<AddChoreScreen> createState() => _AddChoreScreenState();
}

final _digitsOnly = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];

class _AddChoreScreenState extends State<AddChoreScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _desiredIntervalController = TextEditingController(
    text: AppConstants.defaultDesiredIntervalDays.toString(),
  );
  final _maxIntervalController = TextEditingController(
    text: AppConstants.defaultMaxIntervalDays.toString(),
  );
  final _springOverrideController = TextEditingController(text: '0');
  final _summerOverrideController = TextEditingController(text: '0');
  final _autumnOverrideController = TextEditingController(text: '0');
  final _winterOverrideController = TextEditingController(text: '0');

  String _selectedSeason = AppConstants.seasons.first;
  String _selectedIntervalUnit = IntervalUnits.days;

  List<AppUser> _users = [];
  List<Room> _rooms = [];
  String? _selectedDefaultAssigneeId;
  String? _selectedOneTimeAssigneeId;
  final Set<String> _selectedRoomIds = {};
  bool _cleanerEnabled = false;
  bool _isLoadingUsers = true;
  bool _isLoadingRooms = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _desiredIntervalController.dispose();
    _maxIntervalController.dispose();
    _springOverrideController.dispose();
    _summerOverrideController.dispose();
    _autumnOverrideController.dispose();
    _winterOverrideController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final chore = widget.chore;
    if (chore != null) {
      _titleController.text = chore.title;
      _descController.text = chore.description;
      _desiredIntervalController.text = chore.intervalDesiredDays.toString();
      _maxIntervalController.text = chore.intervalMaxDays.toString();
      _selectedSeason = chore.season.isNotEmpty
          ? chore.season
          : AppConstants.seasons.first;
      _selectedIntervalUnit = chore.intervalUnit;
      _selectedDefaultAssigneeId = chore.defaultAssignee?.id;
      _selectedOneTimeAssigneeId = chore.onetimeOnlyAssignee?.id;
      _cleanerEnabled = chore.cleanerEnabled;
      if (chore.room != null) _selectedRoomIds.add(chore.room!.id);
      _springOverrideController.text = (chore.seasonSpringOverride ?? 0)
          .toString();
      _summerOverrideController.text = (chore.seasonSummerOverride ?? 0)
          .toString();
      _autumnOverrideController.text = (chore.seasonAutumnOverride ?? 0)
          .toString();
      _winterOverrideController.text = (chore.seasonWinterOverride ?? 0)
          .toString();
    } else if (widget.initialRoomId != null) {
      _selectedRoomIds.add(widget.initialRoomId!);
    }
    _fetchUsers();
    _fetchRooms();
  }

  Future<void> _fetchUsers() async {
    try {
      final users = await context.read<ChoreService>().fetchUsers();
      if (mounted) {
        setState(() {
          _users = users;
          if (_selectedDefaultAssigneeId != null &&
              !_users.any((u) => u.id == _selectedDefaultAssigneeId)) {
            _selectedDefaultAssigneeId = null;
          }
          if (_selectedOneTimeAssigneeId != null &&
              !_users.any((u) => u.id == _selectedOneTimeAssigneeId)) {
            _selectedOneTimeAssigneeId = null;
          }
          _isLoadingUsers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUsers = false);
    }
  }

  Future<void> _fetchRooms() async {
    try {
      final rooms = await context.read<ChoreService>().fetchRooms();
      if (mounted) {
        setState(() {
          _rooms = rooms;
          _selectedRoomIds.removeWhere(
            (roomId) => !_rooms.any((room) => room.id == roomId),
          );
          _isLoadingRooms = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingRooms = false);
    }
  }

  int _parseOverride(TextEditingController c) => int.tryParse(c.text) ?? 0;

  List<String> _orderedSelectedRoomIds() {
    final roomIds = _selectedRoomIds.toList();
    final currentRoomId = widget.chore?.room?.id;
    if (currentRoomId != null && roomIds.remove(currentRoomId)) {
      return [currentRoomId, ...roomIds];
    }
    return roomIds;
  }

  void _applyTemplate(ChorePreset template) {
    setState(() {
      _titleController.text = template.title;
      _descController.text = template.description;
      _desiredIntervalController.text = template.desiredInterval.toString();
      _maxIntervalController.text = template.maxInterval.toString();
      _selectedIntervalUnit = template.intervalUnit;
      _selectedSeason = AppConstants.seasons.first;
    });
  }

  Future<void> _saveChore() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context)!;

    try {
      final body = <String, dynamic>{
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'interval_desired_days': int.parse(_desiredIntervalController.text),
        'interval_max_days': int.parse(_maxIntervalController.text),
        'interval_unit': _selectedIntervalUnit,
        'season': _selectedSeason,
        'default_assignee': _selectedDefaultAssigneeId ?? '',
        'onetimeonly_assignee': _selectedOneTimeAssigneeId ?? '',
        'cleaner_enabled': _cleanerEnabled,
        'season_spring_override': _parseOverride(_springOverrideController),
        'season_summer_override': _parseOverride(_summerOverrideController),
        'season_autumn_override': _parseOverride(_autumnOverrideController),
        'season_winter_override': _parseOverride(_winterOverrideController),
        'room': _selectedRoomIds.isEmpty ? '' : _orderedSelectedRoomIds().first,
      };

      final service = context.read<ChoreService>();
      final roomIds = _orderedSelectedRoomIds();
      if (widget.chore == null) {
        if (roomIds.length <= 1) {
          await service.createChore(body);
        } else {
          for (final roomId in roomIds) {
            await service.createChore({...body, 'room': roomId});
          }
        }
      } else {
        await service.updateChore(widget.chore!.id, body);
        for (final roomId in roomIds.skip(1)) {
          await service.createChore({...body, 'room': roomId});
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.chore == null ? l10n.choreAdded : l10n.choreUpdated,
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.failedToSave(errorText(l10n, e))),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _validateInterval(AppLocalizations l10n, String? value) {
    final number = int.tryParse(value ?? '');
    return number == null || number < 1 ? l10n.invalidNumber : null;
  }

  String? _validateDeadline(AppLocalizations l10n, String? value) {
    final error = _validateInterval(l10n, value);
    if (error != null) return error;
    final desired = int.tryParse(_desiredIntervalController.text);
    return desired != null && int.parse(value!) < desired
        ? l10n.deadlineBeforeInterval
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPaused =
        _selectedSeason != 'All' &&
        _selectedSeason != ChoreProvider.currentSeason();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chore == null ? l10n.addNewChore : l10n.editChore),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            if (widget.chore == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.templateTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.templateLabel,
                        ),
                        items: ChorePresets.templates(l10n)
                            .map(
                              (template) => DropdownMenuItem(
                                value: template.id,
                                child: Text(template.title),
                              ),
                            )
                            .toList(),
                        onChanged: (id) => _applyTemplate(
                          ChorePresets.templates(
                            l10n,
                          ).firstWhere((template) => template.id == id),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: l10n.choreTitle),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.titleRequired : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: InputDecoration(labelText: l10n.description),
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            if (_isLoadingUsers)
              const Center(child: LinearProgressIndicator())
            else ...[
              DropdownButtonFormField<String?>(
                initialValue: _selectedDefaultAssigneeId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.defaultAssignee),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.unassignedAnyone),
                  ),
                  ..._users.map(
                    (u) => DropdownMenuItem(
                      value: u.id,
                      child: Text(u.displayName),
                    ),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _selectedDefaultAssigneeId = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                initialValue: _selectedOneTimeAssigneeId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.oneTimeOverride),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.noneUseDefault),
                  ),
                  ..._users.map(
                    (u) => DropdownMenuItem(
                      value: u.id,
                      child: Text(u.displayName),
                    ),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _selectedOneTimeAssigneeId = v),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.cleaning_services_outlined),
                title: Text(l10n.showInCleanerList),
                subtitle: Text(l10n.showInCleanerListBody),
                value: _cleanerEnabled,
                onChanged: (value) => setState(() => _cleanerEnabled = value),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoadingRooms)
              const Center(child: LinearProgressIndicator())
            else
              _RoomSelector(
                rooms: _rooms,
                selectedRoomIds: _selectedRoomIds,
                isEditing: widget.chore != null,
                onChanged: (roomIds) {
                  setState(() {
                    _selectedRoomIds
                      ..clear()
                      ..addAll(roomIds);
                  });
                },
              ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _desiredIntervalController,
                    decoration: InputDecoration(
                      labelText: l10n.desiredInterval,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: _digitsOnly,
                    validator: (v) => _validateInterval(l10n, v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    // Rebuilds when a template changes the unit.
                    key: ValueKey(_selectedIntervalUnit),
                    isExpanded: true,
                    initialValue: _selectedIntervalUnit,
                    decoration: InputDecoration(labelText: l10n.unitLabel),
                    items: IntervalUnits.all
                        .map(
                          (u) => DropdownMenuItem(
                            value: u,
                            child: Text(intervalUnitLabel(l10n, u)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedIntervalUnit = v!),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _maxIntervalController,
                    decoration: InputDecoration(labelText: l10n.maxDeadline),
                    keyboardType: TextInputType.number,
                    inputFormatters: _digitsOnly,
                    validator: (v) => _validateDeadline(l10n, v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(_selectedSeason),
              initialValue: _selectedSeason,
              decoration: InputDecoration(
                labelText: l10n.season,
                helperText: isPaused ? l10n.outOfSeasonHint : null,
                helperMaxLines: 3,
              ),
              items: AppConstants.seasons
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(seasonLabel(l10n, s)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedSeason = v!),
            ),
            const SizedBox(height: 8),
            ExpansionTile(
              title: Text(l10n.seasonOverrides),
              subtitle: Text(
                l10n.seasonOverridesSubtitle,
                style: const TextStyle(fontSize: 12),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    children: [
                      _SeasonOverrideField(
                        label: l10n.spring,
                        hint: l10n.seasonFieldHint,
                        controller: _springOverrideController,
                        unit: intervalUnitLabel(l10n, _selectedIntervalUnit),
                      ),
                      const SizedBox(height: 8),
                      _SeasonOverrideField(
                        label: l10n.summer,
                        hint: l10n.seasonFieldHint,
                        controller: _summerOverrideController,
                        unit: intervalUnitLabel(l10n, _selectedIntervalUnit),
                      ),
                      const SizedBox(height: 8),
                      _SeasonOverrideField(
                        label: l10n.autumn,
                        hint: l10n.seasonFieldHint,
                        controller: _autumnOverrideController,
                        unit: intervalUnitLabel(l10n, _selectedIntervalUnit),
                      ),
                      const SizedBox(height: 8),
                      _SeasonOverrideField(
                        label: l10n.winter,
                        hint: l10n.seasonFieldHint,
                        controller: _winterOverrideController,
                        unit: intervalUnitLabel(l10n, _selectedIntervalUnit),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _isSaving
                ? const Center(child: CircularProgressIndicator())
                : FilledButton(
                    onPressed: _saveChore,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    child: Text(
                      widget.chore == null ? l10n.saveChore : l10n.updateChore,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _RoomSelector extends StatelessWidget {
  const _RoomSelector({
    required this.rooms,
    required this.selectedRoomIds,
    required this.isEditing,
    required this.onChanged,
  });

  final List<Room> rooms;
  final Set<String> selectedRoomIds;
  final bool isEditing;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (rooms.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.noRoomsYet),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.assignToRooms,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              isEditing ? l10n.assignToRoomsEdit : l10n.assignToRoomsNew,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: Text(l10n.noRoom),
                  selected: selectedRoomIds.isEmpty,
                  onSelected: (_) => onChanged({}),
                ),
                ...rooms.map((room) {
                  final selected = selectedRoomIds.contains(room.id);
                  return FilterChip(
                    label: Text(room.name),
                    selected: selected,
                    onSelected: (value) {
                      final next = {...selectedRoomIds};
                      if (value) {
                        next.add(room.id);
                      } else {
                        next.remove(room.id);
                      }
                      onChanged(next);
                    },
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SeasonOverrideField extends StatelessWidget {
  const _SeasonOverrideField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.unit,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: '$label ($unit)', hintText: hint),
      keyboardType: TextInputType.number,
      inputFormatters: _digitsOnly,
    );
  }
}
