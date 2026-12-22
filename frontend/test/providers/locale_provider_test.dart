import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('follows the device by default and can return to it', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = LocaleProvider();
    await provider.load();
    expect(provider.locale, isNull);

    await provider.setLocale(const Locale('nl'));
    final saved = LocaleProvider();
    await saved.load();
    expect(saved.locale, const Locale('nl'));

    await saved.clearLocale();
    final cleared = LocaleProvider();
    await cleared.load();
    expect(cleared.locale, isNull);
  });
}
