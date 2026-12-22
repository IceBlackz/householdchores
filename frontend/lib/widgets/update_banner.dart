import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../services/update_service.dart';
import 'error_snack_bar.dart';

/// Offers a newer version of the app when the server has one. Takes no space
/// otherwise.
class UpdateBanner extends StatefulWidget {
  const UpdateBanner({
    super.key,
    required this.serverUrl,
    this.service,
    this.isRequired = false,
  });

  final String serverUrl;
  final UpdateService? service;

  /// The app cannot work with this server, so the update cannot be put off.
  final bool isRequired;

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner>
    with WidgetsBindingObserver {
  static const _checkInterval = Duration(hours: 1);

  late final UpdateService _service = widget.service ?? UpdateService();
  AppUpdate? _update;
  DateTime? _checkedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_check());
  }

  @override
  void didUpdateWidget(UpdateBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serverUrl != widget.serverUrl) unawaited(_check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final checkedAt = _checkedAt;
    if (state == AppLifecycleState.resumed &&
        checkedAt != null &&
        DateTime.now().difference(checkedAt) > _checkInterval) {
      unawaited(_check());
    }
  }

  Future<void> _check() async {
    _checkedAt = DateTime.now();
    final serverUrl = widget.serverUrl;
    final update = await _service.check(
      serverUrl,
      ignorePutOff: widget.isRequired,
    );
    if (!mounted || serverUrl != widget.serverUrl) return;
    setState(() => _update = update);
  }

  Future<void> _start(AppUpdate update) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await _service.start(update);
    } catch (_) {
      // Reported below.
    }
    if (!opened) {
      messenger.showSnackBar(
        errorSnackBar(l10n.updateOpenFailed(update.apkUrl.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final update = _update;
    if (update == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      elevation: 0,
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.system_update_outlined,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.updateAvailable(update.version),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            if (update.apkUrl != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 8),
                child: Text(
                  l10n.updateBody,
                  style: TextStyle(color: colorScheme.onSecondaryContainer),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                children: [
                  if (!widget.isRequired)
                    TextButton(
                      onPressed: () {
                        unawaited(_service.putOff(update));
                        setState(() => _update = null);
                      },
                      child: Text(l10n.updateLater),
                    ),
                  TextButton(
                    onPressed: () => _start(update),
                    child: Text(
                      update.apkUrl == null
                          ? l10n.updateReload
                          : l10n.updateDownload,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
