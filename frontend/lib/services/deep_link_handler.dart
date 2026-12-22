import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/chore_provider.dart';
import '../providers/house_provider.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/login/login_screen.dart';
import 'auth_service.dart';
import 'notification_service.dart';

/// Handles `householdchores://connect?server=https://...`, which the install
/// page opens. Any website can open such a link, so nothing changes until the
/// user has seen the address and agreed.
class DeepLinkHandler extends StatefulWidget {
  const DeepLinkHandler({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  /// The server address in a connect link, or null when the link is not valid.
  static String? serverFrom(Uri link) {
    if (link.scheme != 'householdchores' || link.host != 'connect') return null;
    final url = HouseProvider.normalizeUrl(
      link.queryParameters['server'] ?? '',
    );
    if (url == null) return null;
    final uri = Uri.parse(url);
    // Credentials in an address can disguise the real host.
    if (uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) return null;
    return url;
  }

  @override
  State<DeepLinkHandler> createState() => _DeepLinkHandlerState();
}

class _DeepLinkHandlerState extends State<DeepLinkHandler> {
  StreamSubscription<Uri>? _links;
  bool _isAsking = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) _links = AppLinks().uriLinkStream.listen(_open);
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  Future<void> _open(Uri link) async {
    final server = DeepLinkHandler.serverFrom(link);
    if (server == null || _isAsking) return;
    // A cold start can deliver the link before the first screen exists.
    await WidgetsBinding.instance.endOfFrame;
    final navigator = widget.navigatorKey.currentState;
    if (navigator == null || !mounted) return;

    final houses = context.read<HouseProvider>();
    final chores = context.read<ChoreProvider>();
    if (houses.activeHouseUrl == server) return;
    final l10n = AppLocalizations.of(navigator.context)!;

    _isAsking = true;
    final agreed = await showDialog<bool>(
      context: navigator.context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.connectQuestion),
        content: Text(l10n.connectQuestionBody(server)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.connect),
          ),
        ],
      ),
    );
    _isAsking = false;
    if (agreed != true) return;

    unawaited(NotificationService.instance.cancelAll(l10n));
    chores.reset();
    await houses.connect(server);
    unawaited(
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => AuthService().isLoggedIn
              ? const DashboardScreen()
              : const LoginScreen(),
        ),
        (_) => false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
