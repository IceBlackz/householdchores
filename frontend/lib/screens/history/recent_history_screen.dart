import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/chore_history_entry.dart';
import '../../models/chore_log.dart';
import '../../services/chore_service.dart';
import '../../services/pocketbase_service.dart';
import '../../utils/error_text.dart';
import '../../utils/labels.dart';
import '../../widgets/history_photo.dart';
import 'chore_history_screen.dart';

class RecentHistoryScreen extends StatefulWidget {
  const RecentHistoryScreen({super.key});

  @override
  State<RecentHistoryScreen> createState() => _RecentHistoryScreenState();
}

class _RecentHistoryScreenState extends State<RecentHistoryScreen> {
  List<ChoreHistoryEntry> _entries = [];
  bool _isLoading = true;
  Object? _error;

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
      final entries = await context.read<ChoreService>().fetchRecentHistory();
      if (!mounted) return;
      setState(() {
        _entries = entries;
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

  String _photoUrl(ChoreLog log, String filename) =>
      PocketBaseService().fileUrl(log.collectionId ?? '', log.id, filename);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.taskHistory)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(errorText(l10n, _error!), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _load, child: Text(l10n.retry)),
                  ],
                ),
              ),
            )
          : _entries.isEmpty
          ? Center(child: Text(l10n.noCompletedTasks))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                itemCount: _entries.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final entry = _entries[index];
                  final log = entry.log;
                  final chore = entry.chore;
                  final title = chore?.title ?? l10n.deletedTask;
                  final completedBy = log.completedByName ?? l10n.unknownUser;

                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: chore == null
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ChoreHistoryScreen(chore: chore),
                              ),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.completedByLine(
                                          dateTimeLabel(context, log.created),
                                          completedBy,
                                        ),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (chore != null)
                                  const Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                            if (log.notes.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(log.notes),
                            ],
                            if (log.photoBeforeFilename != null ||
                                log.photoAfterFilename != null) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  if (log.photoBeforeFilename != null)
                                    HistoryPhoto(
                                      url: _photoUrl(
                                        log,
                                        log.photoBeforeFilename!,
                                      ),
                                      label: l10n.before,
                                    ),
                                  if (log.photoAfterFilename != null)
                                    HistoryPhoto(
                                      url: _photoUrl(
                                        log,
                                        log.photoAfterFilename!,
                                      ),
                                      label: l10n.after,
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
