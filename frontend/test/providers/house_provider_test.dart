import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/house_provider.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/pocketbase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _token() {
  String part(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final expires = DateTime.now().add(const Duration(days: 1));
  return '${part({'alg': 'none'})}'
      '.${part({'exp': expires.millisecondsSinceEpoch ~/ 1000})}.x';
}

void main() {
  test('normalizes typed server addresses', () {
    expect(
      HouseProvider.normalizeUrl(' 192.168.1.20:9010/ '),
      'http://192.168.1.20:9010',
    );
    expect(
      HouseProvider.normalizeUrl('https://chores.example.com/'),
      'https://chores.example.com',
    );
    expect(HouseProvider.normalizeUrl(''), isNull);
    expect(HouseProvider.normalizeUrl('ftp://server'), isNull);
  });

  test('falls back to the first house when the active one is gone', () async {
    SharedPreferences.setMockInitialValues({
      'houses': [
        // Written by 1.1, including the removed webhook field.
        jsonEncode({
          'id': '1',
          'name': 'Home',
          'url': 'http://a:9010',
          'haWebhookUrl': null,
        }),
      ],
      'active_house_id': 'deleted',
    });
    await PocketBaseService().loadStorage();
    PocketBaseService().init('http://default');
    final provider = HouseProvider();
    await provider.load();

    expect(provider.activeHouse?.name, 'Home');
    expect(PocketBaseService().client.baseURL, 'http://a:9010');
  });

  test('keeps a separate saved login per server', () async {
    SharedPreferences.setMockInitialValues({});
    final service = PocketBaseService();
    await service.loadStorage();
    service.init('http://a');
    service.client.authStore.save(_token(), null);
    await pumpEventQueue();
    expect(AuthService().isLoggedIn, isTrue);

    service.setBaseUrl('http://b');
    expect(AuthService().isLoggedIn, isFalse);

    service.setBaseUrl('http://a');
    expect(AuthService().isLoggedIn, isTrue);

    AuthService().logout();
    await pumpEventQueue();
    service.init('http://a');
    expect(AuthService().isLoggedIn, isFalse);
  });
}
