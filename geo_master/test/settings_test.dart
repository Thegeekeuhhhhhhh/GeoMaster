import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/main.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    CountryService.memory = [];
    USStatesService.memory = [];
  });

  Future<HomePage> launch(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    tester.platformDispatcher.localeTestValue = locale;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await SettingsService.initialize();
    await tester.pumpWidget(const GeoMasterApp());
    return tester.widget(find.byType(HomePage));
  }

  testWidgets('the first launch follows the device', (tester) async {
    final home = await launch(
      tester,
      locale: const Locale('pt', 'BR'),
      brightness: Brightness.dark,
    );
    expect(home.currentLanguage, AppLanguage.portuguese);
    expect(home.currentTheme, isFalse);
  });

  testWidgets('an unsupported device language gives English', (tester) async {
    final home = await launch(tester, locale: const Locale('it'));
    expect(home.currentLanguage, AppLanguage.english);
    expect(home.currentTheme, isTrue);
  });

  testWidgets('saved choices win over the device', (tester) async {
    final home = await launch(
      tester,
      saved: {'language': 'ja', 'theme': 'light'},
      locale: const Locale('fr'),
      brightness: Brightness.dark,
    );
    expect(home.currentLanguage, AppLanguage.japanese);
    expect(home.currentTheme, isTrue);
  });

  testWidgets('unknown saved values fall back to the device', (tester) async {
    final home = await launch(
      tester,
      saved: {'language': 'xx', 'theme': 'sepia'},
      locale: const Locale('fr'),
      brightness: Brightness.dark,
    );
    expect(home.currentLanguage, AppLanguage.french);
    expect(home.currentTheme, isFalse);
  });

  testWidgets('choices are applied and kept for the next launch', (
    tester,
  ) async {
    final home = await launch(tester);
    home.onLanguageChanged(AppLanguage.german);
    home.onThemeChanged(false);
    await tester.pump();

    final updated = tester.widget<HomePage>(find.byType(HomePage));
    expect(updated.currentLanguage, AppLanguage.german);
    expect(updated.currentTheme, isFalse);

    await SettingsService.initialize();
    expect(SettingsService.language, AppLanguage.german);
    expect(SettingsService.theme, ThemeMode.dark);
  });

  test('the timer is shown until the player hides it', () async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.initialize();
    expect(SettingsService.showTimer, isTrue);
    await SettingsService.setShowTimer(false);
    SettingsService.showTimer = true;
    await SettingsService.initialize();
    expect(SettingsService.showTimer, isFalse);
  });
}
