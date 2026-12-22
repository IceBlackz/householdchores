import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('uses system theme by default', () async {
      final provider = ThemeProvider();
      await provider.load();

      expect(provider.themeMode, ThemeMode.system);
    });

    test('persists dark mode override', () async {
      final provider = ThemeProvider();
      await provider.load();

      await provider.setThemeMode(ThemeMode.dark);

      final nextProvider = ThemeProvider();
      await nextProvider.load();

      expect(nextProvider.themeMode, ThemeMode.dark);
    });

    test('can return to system theme', () async {
      final provider = ThemeProvider();
      await provider.load();
      await provider.setThemeMode(ThemeMode.light);

      await provider.setThemeMode(ThemeMode.system);

      final nextProvider = ThemeProvider();
      await nextProvider.load();

      expect(nextProvider.themeMode, ThemeMode.system);
    });
  });
}
