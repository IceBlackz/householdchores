import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/room.dart';
import '../../l10n/app_localizations.dart';
import '../../models/chore_presets.dart';
import '../../services/chore_service.dart';
import '../../utils/error_text.dart';
import '../../utils/labels.dart';
import '../../utils/room_icons.dart';
import '../add_chore/add_chore_screen.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  List<Room> _rooms = [];
  Map<String, int> _choreCounts = {};
  bool _isLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() {
      _isLoading = _rooms.isEmpty;
      _error = null;
    });
    try {
      final service = context.read<ChoreService>();
      final rooms = await service.fetchRooms();
      final chores = await service.fetchChores();
      if (!mounted) return;
      final counts = <String, int>{};
      for (final chore in chores) {
        final roomId = chore.room?.id;
        if (roomId != null) counts[roomId] = (counts[roomId] ?? 0) + 1;
      }
      setState(() {
        _rooms = rooms;
        _choreCounts = counts;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  /// Runs a change, reloads the list, and reports failures such as a room name
  /// that is already in use.
  Future<bool> _apply(Future<void> Function() change) async {
    try {
      await change();
    } catch (e) {
      if (!mounted) return false;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToSave(errorText(l10n, e))),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return false;
    }
    if (mounted) await _loadRooms();
    return true;
  }

  Future<void> _showRoomDialog({Room? room}) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<ChoreService>();
    final nameController = TextEditingController(text: room?.name ?? '');
    var selectedIconKey = room?.icon.isNotEmpty == true ? room!.icon : 'room';
    final isEditing = room != null;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? l10n.editRoom : l10n.addRoom),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    autofocus: true,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.roomName,
                      hintText: l10n.roomNameHint,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.roomPicture,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: roomIconOptions.map((option) {
                      final selected = option.key == selectedIconKey;
                      return ChoiceChip(
                        avatar: Icon(option.icon, size: 18),
                        label: Text(option.label(l10n)),
                        selected: selected,
                        onSelected: (_) => setDialogState(() {
                          selectedIconKey = option.key;
                        }),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final name = nameController.text.trim();
    if (name.isEmpty) return;

    await _apply(
      () => isEditing
          ? service.updateRoom(room.id, name: name, icon: selectedIconKey)
          : service.createRoom(name: name, icon: selectedIconKey),
    );
  }

  Future<void> _duplicateRoom(Room room) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<ChoreService>();
    final controller = TextEditingController(
      text: l10n.roomCopyName(room.name),
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.duplicateRoomTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.newRoomName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.duplicate),
          ),
        ],
      ),
    );
    if (confirmed != true || controller.text.trim().isEmpty) return;

    await _apply(
      () => service.duplicateRoomWithChores(room, controller.text.trim()),
    );
  }

  Future<void> _deleteRoom(Room room) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<ChoreService>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteRoomTitle),
        content: Text(l10n.deleteRoomBody(room.name)),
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
    if (confirmed != true) return;
    await _apply(() => service.deleteRoom(room.id));
  }

  Future<void> _addSuggestions(Room room) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<ChoreService>();
    final suggestions = ChorePresets.forRoom(room, l10n);
    final chosen = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) {
        final working = suggestions.map((s) => s.id).toSet();
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(l10n.suggestedChoresFor(room.name)),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: suggestions
                    .map(
                      (suggestion) => CheckboxListTile(
                        title: Text(suggestion.title),
                        subtitle: Text(
                          everyIntervalLabel(
                            l10n,
                            suggestion.desiredInterval,
                            suggestion.intervalUnit,
                          ),
                        ),
                        value: working.contains(suggestion.id),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              working.add(suggestion.id);
                            } else {
                              working.remove(suggestion.id);
                            }
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(working),
                child: Text(l10n.addSelected),
              ),
            ],
          ),
        );
      },
    );

    if (chosen == null || chosen.isEmpty) return;
    final added = await _apply(() async {
      for (final suggestion in suggestions) {
        if (!chosen.contains(suggestion.id)) continue;
        await service.createChore(suggestion.toChoreBody(room.id));
      }
    });
    if (!added || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.suggestionsAdded(chosen.length))),
    );
  }

  Future<void> _addChore(Room room) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddChoreScreen(initialRoomId: room.id)),
    );
    if (saved == true && mounted) await _loadRooms();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.roomsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRoomDialog(),
        icon: const Icon(Icons.add),
        label: Text(l10n.addRoom),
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
                  FilledButton(onPressed: _loadRooms, child: Text(l10n.retry)),
                ],
              ),
            )
          : _rooms.isEmpty
          ? _EmptyRooms(onAddRoom: () => _showRoomDialog())
          : RefreshIndicator(
              onRefresh: _loadRooms,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                itemCount: _rooms.length,
                itemBuilder: (context, index) {
                  final room = _rooms[index];
                  return Card(
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                        child: Icon(iconForRoom(room)),
                      ),
                      title: Text(room.name),
                      subtitle: Text(
                        l10n.roomChoreCount(_choreCounts[room.id] ?? 0),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _addChore(room),
                              icon: const Icon(Icons.add_task),
                              label: Text(l10n.addChoreHere),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _addSuggestions(room),
                              icon: const Icon(Icons.lightbulb_outline),
                              label: Text(l10n.suggestedChores),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _duplicateRoom(room),
                              icon: const Icon(Icons.copy_all_outlined),
                              label: Text(l10n.duplicateRoom),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _showRoomDialog(room: room),
                              icon: const Icon(Icons.edit),
                              label: Text(l10n.edit),
                            ),
                            TextButton.icon(
                              onPressed: () => _deleteRoom(room),
                              style: TextButton.styleFrom(
                                foregroundColor: colorScheme.error,
                              ),
                              icon: const Icon(Icons.delete_outline),
                              label: Text(l10n.delete),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _EmptyRooms extends StatelessWidget {
  const _EmptyRooms({required this.onAddRoom});

  final VoidCallback onAddRoom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.meeting_room_outlined,
              size: 52,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.createFirstRoom,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(l10n.createFirstRoomBody, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAddRoom,
              icon: const Icon(Icons.add_home_work_outlined),
              label: Text(l10n.addRoom),
            ),
          ],
        ),
      ),
    );
  }
}
