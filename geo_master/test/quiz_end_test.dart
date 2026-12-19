import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/pages/phone_codes_quiz_page.dart';
import 'package:geo_master/pages/us_capitals_quiz_page.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/quiz_results.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const lang = AppLanguage.english;
  final savedQuizzes = <String>[];
  Completer<void>? slowSave;

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/sign-in/email')) {
      return http.Response(
        '{"user":{"id":"u","email":"a@b.c"},"token":"t"}',
        200,
      );
    }
    if (path.contains('/token')) return http.Response('{"token":"x"}', 200);
    if (path.endsWith('/score_history')) {
      savedQuizzes.add(jsonDecode(request.body)['quiz_type'] as String);
      await slowSave?.future;
    }
    return http.Response('[]', 200, request: request);
  }

  Future<void> signIn() => AuthService.signInWithEmail('a@b.c', 'password');

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await signIn();
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));

    // One country and one state: every quiz ends after one answer.
    Map<String, dynamic> load(String table, bool Function(dynamic) test) =>
        (jsonDecode(File('../data/$table.json').readAsStringSync()) as List)
            .firstWhere(test);
    CountryService.memory = [
      Country.fromJson(load('countries_data', (c) => c['cca2'] == 'FR')),
    ];
    final state = load('us_states_data', (s) => s['name'] == 'Texas');
    USStatesService.memory = [
      USState.fromJson({
        ...state,
        'population': (state['population'] as num).toDouble(),
      }),
    ];
  });

  setUp(() {
    savedQuizzes.clear();
    slowSave = null;
  });

  /// The map pages show a spinner forever in tests, so pumpAndSettle can't be used.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  Future<void> open(WidgetTester tester, Widget quiz) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => quiz),
              ),
              child: const Text('Home'),
            ),
          ),
        ),
      ),
    );
    await tap(tester, 'Home');
    expect(find.text('Home'), findsNothing);
  }

  Future<void> giveUp(WidgetTester tester) async {
    await tap(tester, 'Give Up');
    await tester.tap(find.widgetWithText(TextButton, 'Give Up').last);
    await settle(tester);
    await tap(tester, 'Close');
    await tap(tester, 'See Results');
  }

  Future<void> Function(WidgetTester) type(String answer) => (tester) async {
    await tester.enterText(find.byType(TextField), answer);
    await settle(tester);
  };

  Future<void> choose(WidgetTester tester) async {
    tester.widget<AnswerChoices>(find.byType(AnswerChoices)).onSelected(0);
    await settle(tester);
    await tester.ensureVisible(find.text('See Results'));
    await tap(tester, 'See Results');
  }

  Future<void> submit(WidgetTester tester) async {
    await type('France')(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await tap(tester, 'See Results');
  }

  void expectHome(Type quiz) {
    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(quiz), findsNothing);
  }

  /// The multiple-choice quizzes show their results before the home page.
  Future<void> leaveResults(WidgetTester tester, Widget quiz) async {
    const maps = [CountriesMapPage, PhoneCodesQuizPage, USStatesQuizPage];
    if (maps.contains(quiz.runtimeType)) return;
    expect(find.byType(QuizResults), findsOneWidget);
    await tap(tester, 'Back to Home');
  }

  const countries = CountriesMapPage(language: lang);
  const states = USStatesQuizPage(language: lang);
  final endings =
      <String, (Widget, String, Future<void> Function(WidgetTester))>{
        'countries completed': (countries, 'countries', type('France')),
        'countries given up': (countries, 'countries', giveUp),
        'states completed': (states, 'states', type('Texas')),
        'states given up': (states, 'states', giveUp),
        'flags': (const FlagsQuizPage(language: lang), 'flags', choose),
        'capitals': (
          const CapitalsQuizPage(language: lang),
          'capitals',
          choose,
        ),
        'phone codes': (
          const PhoneCodesQuizPage(language: lang),
          'phone_codes',
          submit,
        ),
        'US capitals': (
          const USCapitalsQuizPage(language: lang),
          'us_capitals',
          choose,
        ),
      };

  for (final MapEntry(key: name, value: (quiz, type, finish))
      in endings.entries) {
    testWidgets('$name, signed in: saves and goes back home', (tester) async {
      await signIn();
      await open(tester, quiz);
      await finish(tester);
      await tap(tester, 'Continue');
      await leaveResults(tester, quiz);
      expectHome(quiz.runtimeType);
      expect(savedQuizzes, [type]);
    });

    testWidgets('$name, guest who skips: goes back home', (tester) async {
      await AuthService.signOut();
      await open(tester, quiz);
      await finish(tester);
      await tap(tester, 'Continue');
      await tap(tester, 'Skip for now');
      await leaveResults(tester, quiz);
      expectHome(quiz.runtimeType);
      expect(savedQuizzes, isEmpty);
    });

    testWidgets('$name, guest who signs in: saves and goes back home', (
      tester,
    ) async {
      await AuthService.signOut();
      await open(tester, quiz);
      await finish(tester);
      await tap(tester, 'Continue');
      await tap(tester, 'Sign In / Sign Up');
      await tap(tester, 'Sign In');
      await leaveResults(tester, quiz);
      expectHome(quiz.runtimeType);
      expect(savedQuizzes, [type]);
    });

    testWidgets('$name, guest who closes the sheet: stays on the quiz', (
      tester,
    ) async {
      await AuthService.signOut();
      await open(tester, quiz);
      await finish(tester);
      await tap(tester, 'Continue');
      await tester.tapAt(const Offset(400, 10));
      await settle(tester);
      expect(find.text('Skip for now'), findsNothing);
      expect(find.byType(QuizResults), findsNothing);
      expect(find.byWidget(quiz), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expectHome(quiz.runtimeType);
    });
  }

  for (final signedIn in [true, false]) {
    testWidgets('See Results does nothing during a slow save '
        '(${signedIn ? 'signed in' : 'guest who signs in'})', (tester) async {
      await (signedIn ? signIn() : AuthService.signOut());
      await open(tester, const FlagsQuizPage(language: lang));
      await choose(tester);
      final save = slowSave = Completer();
      await tap(tester, 'Continue');
      if (!signedIn) {
        await tap(tester, 'Sign In / Sign Up');
        await tap(tester, 'Sign In');
      }
      await tap(tester, 'See Results');
      expect(find.text('Continue'), findsNothing);
      save.complete();
      await settle(tester);
      expect(find.byType(QuizResults), findsOneWidget);
      expect(savedQuizzes, ['flags']);
    });
  }

  testWidgets('phone codes: See Results does nothing during a slow save', (
    tester,
  ) async {
    await signIn();
    await open(tester, const PhoneCodesQuizPage(language: lang));
    await submit(tester);
    final save = slowSave = Completer();
    await tap(tester, 'Continue');
    await tap(tester, 'See Results');
    expect(find.text('Continue'), findsNothing);
    save.complete();
    await settle(tester);
    expectHome(PhoneCodesQuizPage);
    expect(savedQuizzes, ['phone_codes']);
  });

  testWidgets('a guest who cancels the sign-in can see the results again', (
    tester,
  ) async {
    await AuthService.signOut();
    await open(tester, const FlagsQuizPage(language: lang));
    await choose(tester);
    await tap(tester, 'Continue');
    await tap(tester, 'Sign In / Sign Up');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tap(tester, 'See Results');
    await tap(tester, 'Continue');
    await tap(tester, 'Skip for now');
    expect(find.byType(QuizResults), findsOneWidget);
    expect(savedQuizzes, isEmpty);
  });

  testWidgets('a practice map shows the result, then goes back home', (
    tester,
  ) async {
    await signIn();
    await open(
      tester,
      const CountriesMapPage(
        language: lang,
        setup: QuizSetup.all(continent: Continent.europe),
      ),
    );
    await type('France')(tester);
    expect(find.textContaining('not saved'), findsOneWidget);
    await tap(tester, 'Continue');
    expectHome(CountriesMapPage);
    expect(savedQuizzes, isEmpty);
  });

  testWidgets('leaving while the score is saving does not close the home', (
    tester,
  ) async {
    await signIn();
    await open(tester, countries);
    await giveUp(tester);
    slowSave = Completer();
    await tap(tester, 'Continue');
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    slowSave!.complete();
    await settle(tester);
    expectHome(CountriesMapPage);
  });
}
