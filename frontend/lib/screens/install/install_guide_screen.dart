import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/house_provider.dart';
import '../../services/web_navigation.dart';
import '../../widgets/qr_code.dart';

class InstallGuideScreen extends StatelessWidget {
  const InstallGuideScreen({super.key});

  /// The web address that belongs to a server address. The API port 9010 only
  /// serves data; the install page is on 9011.
  static String webAddressFor(String serverUrl) {
    final uri = Uri.parse(serverUrl);
    return (uri.port == 9010 ? uri.replace(port: 9011) : uri)
        .toString()
        .replaceAll(RegExp(r'/+$'), '');
  }

  static const _installPath = '/install.html';
  static const _apkPath = '/downloads/householdchores-latest.apk';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final serverUrl = context.read<HouseProvider>().activeHouseUrl;

    final webAddress = canOpenWebLinks
        ? absoluteWebUrl('')
        : webAddressFor(serverUrl);
    String address(String path) => '$webAddress$path';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.installApp)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    l10n.connectPhone,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.connectPhoneBody, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  QrCodeView(data: address(_installPath)),
                  const SizedBox(height: 8),
                  SelectableText(
                    address(_installPath),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          _GuideCard(
            icon: Icons.android,
            title: l10n.installApkTitle,
            body: l10n.installApkBody,
            url: address(_apkPath),
            buttonLabel: l10n.installDownloadApk,
            onPressed: canOpenWebLinks ? () => openWebPath(_apkPath) : null,
          ),
          _GuideCard(
            icon: Icons.language,
            title: l10n.installWebTitle,
            body: l10n.installWebBody,
            url: address(_installPath),
            buttonLabel: l10n.installOpenPage,
            onPressed: canOpenWebLinks ? () => openWebPath(_installPath) : null,
          ),
          _GuideCard(
            icon: Icons.phone_iphone,
            title: l10n.installIosTitle,
            body: l10n.installIosBody,
          ),
          _GuideCard(
            icon: Icons.https,
            title: l10n.installHttpsTitle,
            body: l10n.installHttpsBody,
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.icon,
    required this.title,
    required this.body,
    this.url,
    this.buttonLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? url;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              child: Icon(icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(body),
                  if (url != null) ...[
                    const SizedBox(height: 8),
                    SelectableText(url!, style: theme.textTheme.bodySmall),
                  ],
                  if (onPressed != null) ...[
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onPressed,
                      icon: const Icon(Icons.open_in_new),
                      label: Text(buttonLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
