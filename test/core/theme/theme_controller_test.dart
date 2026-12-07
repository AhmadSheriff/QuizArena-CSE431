import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/theme/app_spacing.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/core/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('unknown theme values fall back to system', () {
    expect(decodeThemeMode(null), ThemeMode.system);
    expect(decodeThemeMode('nope'), ThemeMode.system);
    expect(encodeThemeMode(ThemeMode.dark), 'dark');
  });

  test('setMode restores on the next load', () async {
    final controller = await ThemeController.load();
    expect(controller.mode, ThemeMode.system);

    await controller.setMode(ThemeMode.dark);

    final restored = await ThemeController.load();
    expect(restored.mode, ThemeMode.dark);
  });

  test('both themes register the spacing scale', () {
    expect(AppTheme.light().extension<AppSpacing>(), AppSpacing.standard);
    expect(AppTheme.dark().extension<AppSpacing>(), AppSpacing.standard);
    expect(AppTheme.light().useMaterial3, isTrue);
    expect(AppTheme.dark().brightness, Brightness.dark);
  });
}
