import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/screens/install/install_guide_screen.dart';
import 'package:frontend/services/deep_link_handler.dart';
import 'package:frontend/services/version_service.dart';

void main() {
  String? server(String link) => DeepLinkHandler.serverFrom(Uri.parse(link));

  test('reads the server from a connect link', () {
    expect(
      server(
        'householdchores://connect?server=http%3A%2F%2F192.168.1.5%3A9011',
      ),
      'http://192.168.1.5:9011',
    );
  });

  test('refuses anything unexpected', () {
    for (final link in [
      'householdchores://connect',
      'householdchores://other?server=http://a',
      'https://connect?server=http://a',
      'householdchores://connect?server=javascript:alert(1)',
      'householdchores://connect?server=file:///etc/passwd',
      'householdchores://connect?server=https%3A%2F%2Fmybank.nl%40evil.com',
      'householdchores://connect?server=https%3A%2F%2Fa.nl%3Fx%3D1',
    ]) {
      expect(server(link), isNull, reason: link);
    }
  });

  test('the QR code points to the web port', () {
    expect(
      InstallGuideScreen.webAddressFor('http://10.0.0.5:9010'),
      'http://10.0.0.5:9011',
    );
    expect(
      InstallGuideScreen.webAddressFor('https://chores.example.com'),
      'https://chores.example.com',
    );
  });

  test('compares versions by number', () {
    expect(VersionService.compareVersions('1.10.0', '1.9.9'), isPositive);
    expect(VersionService.compareVersions('1.2.0', '1.3.0'), isNegative);
    expect(VersionService.compareVersions('1.3', '1.3.0'), 0);
  });
}
