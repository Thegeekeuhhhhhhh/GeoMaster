import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../enums/app_language.dart';

/// The language, the theme and the timer chosen by the player, kept on the device.
class SettingsService {
  static const _languageKey = 'language';
  // web/theme.js reads this key too, to color the page before the app loads.
  static const _themeKey = 'theme';
  static const _showTimerKey = 'show_timer';

  static AppLanguage language = AppLanguage.english;
  static ThemeMode theme = ThemeMode.system;
  static bool showTimer = true;

  /// Loads the saved choices, or the device settings. Call once before runApp.
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    language =
        _languageFor(prefs.getString(_languageKey)) ??
        _languageFor(device.languageCode) ??
        AppLanguage.english;
    theme =
        ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ??
        ThemeMode.system;
    showTimer = prefs.getBool(_showTimerKey) ?? true;
  }

  static Future<void> setLanguage(AppLanguage value) async {
    language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, value.localeCode);
  }

  static Future<void> setTheme(ThemeMode value) async {
    theme = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, value.name);
  }

  static Future<void> setShowTimer(bool value) async {
    showTimer = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showTimerKey, value);
  }

  static AppLanguage? _languageFor(String? code) =>
      AppLanguage.values.where((lang) => lang.localeCode == code).firstOrNull;
}
