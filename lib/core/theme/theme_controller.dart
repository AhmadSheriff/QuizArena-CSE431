import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves the user's [ThemeMode] and restores it on the next launch.
class ThemeController extends ChangeNotifier {
  ThemeController(this._mode);

  static const storageKey = 'theme_mode';

  ThemeMode _mode;

  ThemeMode get mode => _mode;

  static Future<ThemeController> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeController(decodeThemeMode(prefs.getString(storageKey)));
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) {
      return;
    }
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, encodeThemeMode(mode));
  }
}

String encodeThemeMode(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => 'system',
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
  };
}

ThemeMode decodeThemeMode(String? raw) {
  return switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
