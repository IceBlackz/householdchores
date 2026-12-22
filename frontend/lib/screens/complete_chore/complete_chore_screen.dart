import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/app_user.dart';
import '../../models/chore.dart';
import '../../providers/chore_provider.dart';
import '../../services/auth_service.dart';
import '../../services/chore_service.dart';
import '../../utils/error_text.dart';

/// Pops with the ID of the new log when the chore was completed.
class CompleteChoreScreen extends StatefulWidget {
  const CompleteChoreScreen({super.key, required this.chore});
  final Chore chore;

  @override
  State<CompleteChoreScreen> createState() => _CompleteChoreScreenState();
}

class _CompleteChoreScreenState extends State<CompleteChoreScreen> {
  final _notesController = TextEditingController();
  final _picker = ImagePicker();

  XFile? _beforePhoto;
  XFile? _afterPhoto;
  bool _isSaving = false;

  List<AppUser> _users = [];
  String? _selectedUserId;
  bool _loadingUsers = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    try {
      final currentUserId = context.read<AuthService>().currentUserId;
      if (context.read<AuthService>().isCurrentUserCleaner) {
        if (mounted) {
          setState(() {
            _selectedUserId = currentUserId;
            _loadingUsers = false;
          });
        }
        return;
      }
      final users = await context.read<ChoreService>().fetchUsers();
      if (mounted) {
        setState(() {
          _users = users;
          // Default to the logged-in user
          _selectedUserId = users.any((u) => u.id == currentUserId)
              ? currentUserId
              : (users.isNotEmpty ? users.first.id : null);
          _loadingUsers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingUsers = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isBefore, ImageSource source) async {
    try {
      // Full-size phone photos exceed the 5 MB server limit.
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 82,
      );
      if (image == null || !mounted) return;
      setState(() => isBefore ? _beforePhoto = image : _afterPhoto = image);
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _chooseImageSource(bool isBefore) async {
    final l10n = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    await _pickImage(isBefore, source);
  }

  void _showError(Object error) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.failedToSubmit(errorText(l10n, error))),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Future<void> _submitLog() async {
    setState(() => _isSaving = true);
    try {
      final currentUserId = context.read<AuthService>().currentUserId ?? '';
      final logId = await context.read<ChoreProvider>().completeChore(
        widget.chore.id,
        currentUserId,
        completedBy: _selectedUserId,
        photoBefore: _beforePhoto,
        photoAfter: _afterPhoto,
        notes: _notesController.text,
      );
      if (mounted) Navigator.of(context).pop(logId);
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authService = context.read<AuthService>();
    final isCleaner = authService.isCurrentUserCleaner;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.completeChore(widget.chore.title))),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            l10n.markingTaskAsDone,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),

          // Completed-by picker — defaults to logged-in user
          if (_loadingUsers)
            const LinearProgressIndicator()
          else if (isCleaner)
            InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.completedBy,
                prefixIcon: const Icon(Icons.cleaning_services_outlined),
                border: const OutlineInputBorder(),
              ),
              child: Text(authService.currentUserName ?? l10n.unknownUser),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: _selectedUserId,
              decoration: InputDecoration(
                labelText: l10n.completedBy,
                prefixIcon: const Icon(Icons.person),
                border: const OutlineInputBorder(),
              ),
              items: _users
                  .map(
                    (u) => DropdownMenuItem(
                      value: u.id,
                      child: Text(u.displayName),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedUserId = v),
            ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _chooseImageSource(true),
            icon: const Icon(Icons.camera_alt),
            label: Text(
              _beforePhoto == null
                  ? l10n.attachBeforePhoto
                  : l10n.beforePhotoSelected,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _chooseImageSource(false),
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(
              _afterPhoto == null
                  ? l10n.attachAfterPhoto
                  : l10n.afterPhotoSelected,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _notesController,
            decoration: InputDecoration(
              labelText: l10n.notes,
              hintText: l10n.notesHint,
              border: const OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 32),
          _isSaving
              ? const Center(child: CircularProgressIndicator())
              : FilledButton(
                  onPressed: _submitLog,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Text(
                    l10n.submitCompletion,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
        ],
      ),
    );
  }
}
