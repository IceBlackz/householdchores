import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import 'version_service.dart';
import 'web_navigation.dart';

class AppUpdate {
  const AppUpdate({required this.version, this.apkUrl});

  final String version;

  /// Null in the web app, which only has to reload.
  final Uri? apkUrl;
}

/// Finds out whether the connected server offers a newer version of this app.
/// The server image contains the matching web app and APK.
class UpdateService {
  UpdateService({
    http.Client? client,
    this.appVersion = AppConfig.appVersion,
    bool? isWeb,
    TargetPlatform? platform,
  }) : _client = client ?? http.Client(),
       _isWeb = isWeb ?? kIsWeb,
       _platform = platform ?? defaultTargetPlatform;

  static const _timeout = Duration(seconds: 5);
  static const _remindAfter = Duration(days: 7);
  static const _apkPath = '/downloads/householdchores-latest.apk';

  final http.Client _client;
  final String appVersion;
  final bool _isWeb;
  final TargetPlatform _platform;

  /// The web address that belongs to a server address. The API port 9010 only
  /// serves data; web pages and downloads are on 9011.
  static String webAddressFor(String serverUrl) {
    final uri = Uri.parse(serverUrl);
    return (uri.port == 9010 ? uri.replace(port: 9011) : uri)
        .toString()
        .replaceAll(RegExp(r'/+$'), '');
  }

  /// Null when the app is up to date, the update was put off, or it is not
  /// certain that the server offers one.
  Future<AppUpdate?> check(
    String serverUrl, {
    bool ignorePutOff = false,
  }) async {
    // iPhones cannot install an app from the server.
    if (!_isWeb && _platform != TargetPlatform.android) return null;

    try {
      final versionUri = VersionService.versionUriFor(serverUrl);
      if (versionUri == null) return null;
      final response = await _client.get(versionUri).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final version = (jsonDecode(response.body) as Map)['version'] as String;
      if (VersionService.compareVersions(version, appVersion) <= 0) return null;
      if (!ignorePutOff && await _isPutOff(version)) return null;
      if (_isWeb) return AppUpdate(version: version);

      // Not every setup serves the APK, so never offer a dead link.
      final apkUrl = Uri.parse('${webAddressFor(serverUrl)}$_apkPath');
      final apk = await _client.head(apkUrl).timeout(_timeout);
      if (apk.statusCode != 200) return null;
      return AppUpdate(version: version, apkUrl: apkUrl);
    } catch (_) {
      // An update check must never get in the way.
      return null;
    }
  }

  Future<bool> _isPutOff(String version) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('update.putOffVersion') != version) return false;
    final since = DateTime.fromMillisecondsSinceEpoch(
      prefs.getInt('update.putOffAt') ?? 0,
    );
    return DateTime.now().difference(since) < _remindAfter;
  }

  /// Stays quiet about [update] for a week. A newer version shows up at once.
  Future<void> putOff(AppUpdate update) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('update.putOffVersion', update.version);
    await prefs.setInt(
      'update.putOffAt',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Opens the download in the browser. Android then asks to install it, and
  /// refuses an APK that is not signed with the same key as this app.
  Future<bool> start(AppUpdate update) async {
    final apkUrl = update.apkUrl;
    if (apkUrl == null) {
      openWebPath('/');
      return true;
    }
    return launchUrl(apkUrl, mode: LaunchMode.externalApplication);
  }
}
