import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../enums/app_language.dart';

/// The language and the theme chosen by the player, kept on the device.
class SettingsService {
  static const _languageKey = 'language';
  // web/theme.js reads this key too, to color the page before the app loads.
  static const _themeKey = 'theme';

  static AppLanguage language = AppLanguage.english;
  static ThemeMode theme = ThemeMode.system;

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

  static AppLanguage? _languageFor(String? code) =>
      AppLanguage.values.where((lang) => lang.localeCode == code).firstOrNull;
}
