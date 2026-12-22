import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/config/localizations.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/services/update_service.dart';
import 'package:frontend/widgets/update_banner.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var serverVersion = '1.5.0';
  var apkStatus = 200;
  final requests = <String>[];

  UpdateService service({
    bool isWeb = false,
    TargetPlatform platform = TargetPlatform.android,
  }) {
    return UpdateService(
      appVersion: '1.4.0',
      isWeb: isWeb,
      platform: platform,
      client: MockClient((request) async {
        requests.add('${request.method} ${request.url}');
        return request.method == 'HEAD'
            ? http.Response('', apkStatus)
            : http.Response('{"version":"$serverVersion"}', 200);
      }),
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    serverVersion = '1.5.0';
    apkStatus = 200;
    requests.clear();
  });

  test('offers the APK of a newer server', () async {
    final update = await service().check('http://10.0.0.5:9010');
    expect(update?.version, '1.5.0');
    expect(requests, [
      'GET http://10.0.0.5:9010/api/householdchores/version',
      'HEAD http://10.0.0.5:9011/downloads/householdchores-latest.apk',
    ]);
  });

  test('is quiet when there is nothing to install', () async {
    for (final version in ['1.4.0', '1.3.9', 'unknown']) {
      serverVersion = version;
      expect(await service().check('http://a'), isNull, reason: version);
    }
    serverVersion = '1.5.0';
    apkStatus = 404;
    expect(await service().check('http://a'), isNull);
    expect(
      await service(platform: TargetPlatform.iOS).check('http://a'),
      isNull,
    );
  });

  test('the web app only needs a reload', () async {
    final update = await service(isWeb: true).check('http://a');
    expect(update?.version, '1.5.0');
    expect(update?.apkUrl, isNull);
  });

  test('putting off is per version, and never for a required update', () async {
    final update = await service().check('http://a');
    await service().putOff(update!);
    expect(await service().check('http://a'), isNull);
    expect(await service().check('http://a', ignorePutOff: true), isNotNull);

    serverVersion = '1.5.1';
    expect(await service().check('http://a'), isNotNull);
  });

  testWidgets('banner appears and can be dismissed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: UpdateBanner(serverUrl: 'http://a', service: service()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Version 1.5.0 is available'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Version 1.5.0 is available'), findsNothing);
  });
}
