import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/house_provider.dart';
import '../../services/web_navigation.dart';
import 'package:provider/provider.dart';

class InstallGuideScreen extends StatelessWidget {
  const InstallGuideScreen({super.key});

  static const _installPath = '/install.html';
  static const _apkPath = '/downloads/householdchores-latest.apk';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final serverUrl = context.read<HouseProvider>().activeHouseUrl;

    // The Android app talks to the API port, while these pages live on the web
    // port, so there only a proxied (portless) address can be shown reliably.
    String? address(String path) {
      if (canOpenWebLinks) return absoluteWebUrl(path);
      return Uri.parse(serverUrl).hasPort ? null : '$serverUrl$path';
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.installApp)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.installHeadline,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.installIntro),
          const SizedBox(height: 16),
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
