import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/game.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/pages/border_journey_page.dart';
import 'package:geo_master/pages/country_tries_page.dart';
import 'package:geo_master/pages/flashcards_page.dart';
import 'package:geo_master/pages/higher_lower_page.dart';
import 'package:geo_master/pages/mystery_country_page.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/pages/leaderboard_page.dart';
import 'package:geo_master/pages/locate_countries_page.dart';
import 'package:geo_master/pages/locate_states_page.dart';
import 'package:geo_master/pages/phone_codes_quiz_page.dart';
import 'package:geo_master/pages/privacy_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/pages/reset_password_page.dart';
import 'package:geo_master/pages/neighbours_quiz_page.dart';
import 'package:geo_master/pages/us_capitals_quiz_page.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/load_error.dart';
import 'package:geo_master/widgets/quiz_results.dart';
import 'package:geo_master/widgets/quiz_setup_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  List<dynamic> load(String table) =>
      jsonDecode(File('../data/$table.json').readAsStringSync()) as List;

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    CountryService.memory = [
      for (final json in load('countries_data')) Country.fromJson(json),
    ];
    USStatesService.memory = [
      for (final json in load('us_states_data'))
        USState.fromJson({
          ...json,
          'population': (json['population'] as num).toDouble(),
        }),
    ];
  });

  const lang = AppLanguage.french;
  setUpAll(() => SettingsService.language = lang);
  final pages = <String, Widget>{
    'home': HomePage(
      currentLanguage: lang,
      onLanguageChanged: (_) {},
      currentTheme: true,
      onThemeChanged: (_) {},
      l10n: AppStrings.of(lang),
    ),
    'load error': Scaffold(
      body: LoadError(l10n: AppStrings.of(lang), onRetry: () {}),
    ),
    'game options': Scaffold(
      body: QuizSetupSheet(
        game: Game(
          icon: 'flags',
          title: AppStrings.of(lang).flagsTitle,
          description: AppStrings.of(lang).flagsDesc,
          color: Colors.blue,
          modes: const [GameMode.choose, GameMode.type, GameMode.map],
          hasContinents: true,
          total: (_) => 195,
          page: (_) => const SizedBox(),
        ),
        l10n: AppStrings.of(lang),
      ),
    ),
    'sign-in': const AuthPage(),
    'forgotten password': const ResetPasswordPage(),
    'new password': const ResetPasswordPage(token: 'abc'),
    'profile': const ProfilePage(),
    'privacy': const PrivacyPage(),
    // Without a server: leaderboard_test.dart does the same with players.
    'leaderboard': const LeaderboardPage(),
    'flags': const FlagsQuizPage(language: lang),
    'capitals': const CapitalsQuizPage(language: lang),
    'typed flags': const FlagsQuizPage(
      language: lang,
      setup: QuizSetup(mode: GameMode.type),
    ),
    'typed US capitals': const USCapitalsQuizPage(
      language: lang,
      setup: QuizSetup(mode: GameMode.type),
    ),
    'countries on the map': const LocateCountriesPage(language: lang),
    'states on the map': const LocateStatesPage(language: lang),
    'neighbours': const NeighboursQuizPage(language: lang),
    'US capitals': const USCapitalsQuizPage(language: lang),
    'quiz results': Scaffold(
      body: QuizResults(
        score: 18,
        total: 20,
        time: const Duration(hours: 1, minutes: 23, seconds: 45),
        mistakes: const [
          (
            QuizQuestion(
              prompt: NamePrompt('Saint-Vincent-et-les-Grenadines'),
              labels: ['Kingstown', 'Sri Jayawardenepura Kotte'],
              correctIndex: 0,
            ),
            'Sri Jayawardenepura Kotte',
          ),
        ],
        practice: true,
        onPlayAgain: () {},
        onPracticeMistakes: () {},
        l10n: AppStrings.of(lang),
      ),
    ),
    'countries': const CountriesMapPage(language: lang),
    'phone codes': const PhoneCodesQuizPage(language: lang),
    'states': const USStatesQuizPage(language: lang),
    'higher or lower': const HigherLowerPage(
      language: lang,
      setup: QuizSetup(questionCount: 50),
    ),
    'mystery country': const MysteryCountryPage(
      language: lang,
      setup: QuizSetup(questionCount: 5),
    ),
    '7 tries': const CountryTriesPage(
      language: lang,
      setup: QuizSetup(questionCount: 5),
    ),
    'border journey': const BorderJourneyPage(
      language: lang,
      setup: QuizSetup(questionCount: 5),
    ),
    for (final deck in [GameMode.flagCards, GameMode.capitalCards])
      deck.name: FlashcardsPage(
        language: lang,
        setup: QuizSetup(mode: deck),
      ),
  };

  Widget app(Widget page, Brightness brightness, [double textScale = 1]) =>
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A73E8),
            brightness: brightness,
          ),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: page,
      );

  for (final MapEntry(key: name, value: page) in pages.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('$name meets the guidelines (${brightness.name})', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(app(page, brightness));
        await tester.pump(const Duration(seconds: 1));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('$name fits a small phone with text at 200%', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(page, Brightness.light, 2));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a quiz can be answered with the keyboard', (tester) async {
    var selected = -1;
    await tester.pumpWidget(
      app(
        Scaffold(
          body: AnswerChoices(
            labels: const ['Paris', 'Rome'],
            correctIndex: 0,
            selectedIndex: null,
            onSelected: (i) => selected = i,
            l10n: AppStrings.of(AppLanguage.english),
          ),
        ),
        Brightness.light,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(selected, 1);
  });
}
