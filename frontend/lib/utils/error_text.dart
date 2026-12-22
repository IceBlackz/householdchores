import 'dart:async';
import 'package:pocketbase/pocketbase.dart';
import '../l10n/app_localizations.dart';
import '../providers/chore_provider.dart' show PhotoNeedsConnection;

/// Turns an exception into a message a household member can act on.
String errorText(AppLocalizations l10n, Object error) {
  if (error is TimeoutException) return l10n.cannotConnect;
  if (error is PhotoNeedsConnection) return l10n.photoNeedsConnection;
  if (error is! ClientException) return error.toString();

  switch (error.statusCode) {
    case 0:
      return l10n.cannotConnect;
    case 401:
    case 403:
      return l10n.noPermission;
    case 429:
      return l10n.tooManyAttempts;
    case 413:
      return l10n.photoTooLarge;
  }

  // PocketBase reports field problems (such as a duplicate email) in `data`.
  final data = error.response['data'];
  if (data is Map) {
    final details = [
      for (final entry in data.entries)
        if (entry.value is Map && entry.value['message'] != null)
          '${entry.key}: ${entry.value['message']}',
    ];
    if (details.isNotEmpty) return details.join('\n');
  }
  return error.response['message']?.toString() ?? error.toString();
}
