import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/phone_codes_quiz_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/zoomable_map.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeStopwatch extends Fake implements Stopwatch {
  @override
  Duration elapsed = Duration.zero;
}

void main() {
  const lang = AppLanguage.english;
  final l10n = AppStrings.of(lang);

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    String body = '[]';
    if (path.endsWith('/sign-in/email')) {
      body = '{"user":{"id":"u","email":"a@b.c"},"token":"t"}';
    } else if (path.contains('/token')) {
      body = '{"token":"x"}';
    } else if (path.endsWith('/best_scores')) {
      body = jsonEncode([
        for (final (type, ms) in [('flags', 65432), ('states', null)])
          {
            'quiz_type': type,
            'best_score': 7,
            'total': 10,
            'duration_ms': ms,
            'updated_at': '2026-12-01T10:00:00Z',
          },
      ]);
    } else if (path.endsWith('/score_history')) {
      body = jsonEncode([
        for (final ms in [3723000, null])
          {
            'quiz_type': 'flags',
            'score': 5,
            'total': 10,
            'duration_ms': ms,
            'played_at': '2026-12-01T10:00:00Z',
          },
      ]);
    }
    return http.Response(body, 200, request: request);
  }

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await AuthService.signInWithEmail('a@b.c', 'password');
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));

    List<dynamic> load(String table) =>
        jsonDecode(File('../data/$table.json').readAsStringSync()) as List;
    CountryService.memory = [
      for (final json in load('countries_data'))
        if (['FR', 'JP'].contains(json['cca2'])) Country.fromJson(json),
    ];
    USStatesService.memory = [
      for (final json in load('us_states_data'))
        if (['Texas', 'Ohio'].contains(json['name']))
          USState.fromJson({
            ...json,
            'population': (json['population'] as num).toDouble(),
          }),
    ];
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SettingsService.showTimer = true;
  });

  /// The map pages never settle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Stopwatch stopwatch(WidgetTester tester) =>
      tester.widget<QuizTimer>(find.byType(QuizTimer)).stopwatch;

  final finalTime = find.textContaining(RegExp(r'^Time: \d+:\d\d$'));

  test('a time is short, with hours only when needed', () {
    expect(formatTime(const Duration(milliseconds: 999)), '0:00');
    expect(formatTime(const Duration(seconds: 65)), '1:05');
    expect(formatTime(const Duration(minutes: 59, seconds: 59)), '59:59');
    expect(formatTime(const Duration(hours: 1, seconds: 7)), '1:00:07');
    expect(formatTime(const Duration(hours: 25)), '25:00:00');
  });

  testWidgets('shows every second, quietly, and can be hidden for good', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final watch = _FakeStopwatch();
    Widget quiz(Key key) => MaterialApp(
      key: key,
      home: Scaffold(
        body: Row(
          children: [
            QuizTimer(stopwatch: watch, l10n: l10n),
            Semantics(liveRegion: true, child: const Text('Score: 0')),
          ],
        ),
      ),
    );
    await tester.pumpWidget(quiz(const Key('1')));
    expect(find.text('0:00'), findsOneWidget);

    watch.elapsed = const Duration(milliseconds: 1400);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:01'), findsOneWidget);
    // Back on the second after a late start.
    watch.elapsed = const Duration(seconds: 2);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('0:02'), findsOneWidget);

    expect(
      tester.getSemantics(find.text('0:02')),
      matchesSemantics(label: 'Time: 0:02'),
    );
    expect(
      tester.getSemantics(find.text('Score: 0')),
      matchesSemantics(label: 'Score: 0', isLiveRegion: true),
    );

    await tester.tap(find.byTooltip('Hide the timer'));
    await tester.pump();
    expect(find.text('0:02'), findsNothing);
    await tester.pumpWidget(quiz(const Key('2')));
    expect(find.text('0:02'), findsNothing);
    await tester.tap(find.byTooltip('Show the timer'));
    await tester.pump();
    expect(find.text('0:02'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a quiz stops the time at the last answer and restarts it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChoiceQuiz(
          quizType: 'flags',
          title: 'Quiz',
          instruction: 'Which one?',
          questions: [
            for (final name in ['France', 'Japan'])
              QuizQuestion(
                prompt: NamePrompt(name),
                labels: const ['yes', 'no'],
                correctIndex: 0,
              ),
          ],
          setup: const QuizSetup(questionCount: 10),
          l10n: l10n,
        ),
      ),
    );
    Future<void> answer() async {
      tester.widget<AnswerChoices>(find.byType(AnswerChoices)).onSelected(0);
      await settle(tester);
    }

    final first = stopwatch(tester);
    await answer();
    expect(first.isRunning, isTrue);
    await tap(tester, find.text('Next →'));
    await answer();
    expect(first.isRunning, isFalse);
    // Hidden or not, the time is given at the end.
    await tap(tester, find.byTooltip('Hide the timer'));
    await tap(tester, find.text('See Results'));
    expect(finalTime, findsOneWidget);

    await tap(tester, find.text('Play Again'));
    expect(stopwatch(tester), isNot(same(first)));
    expect(stopwatch(tester).isRunning, isTrue);
  });

  for (final (quiz, answers) in [
    (const CountriesMapPage(language: lang), ['France', 'Japan']),
    (const USStatesQuizPage(language: lang), ['Texas', 'Ohio']),
  ]) {
    Future<void> open(WidgetTester tester) async {
      // Large assets are decoded in an isolate, which needs real time.
      await tester.runAsync(() async {
        await rootBundle.loadString('assets/world_map.svg');
        await rootBundle.loadString('assets/us_map.svg');
      });
      await tester.pumpWidget(MaterialApp(home: quiz));
      for (var i = 0; i < 50; i++) {
        if (find.byType(ZoomableMap).evaluate().isNotEmpty) break;
        await tester.runAsync(pumpEventQueue);
        await settle(tester);
      }
    }

    testWidgets('${answers.first}: the map is not rebuilt every second', (
      tester,
    ) async {
      await open(tester);
      final map = tester.widget(find.byType(ZoomableMap));
      final timer = tester.widget<Text>(find.text('0:00'));
      await tester.pump(const Duration(seconds: 3));
      expect(tester.widget(find.byType(ZoomableMap)), same(map));
      expect(tester.widget(find.text('0:00')), isNot(same(timer)));
    });

    testWidgets('${answers.first}: the last answer stops the time', (
      tester,
    ) async {
      await open(tester);
      final watch = stopwatch(tester);
      for (final answer in answers) {
        expect(watch.isRunning, isTrue);
        await tester.enterText(find.byType(TextField), answer);
        await settle(tester);
      }
      expect(watch.isRunning, isFalse);
      expect(finalTime, findsOneWidget);
    });

    testWidgets('${answers.first}: only a confirmed Give Up stops the time', (
      tester,
    ) async {
      await open(tester);
      final watch = stopwatch(tester);
      await tap(tester, find.text('Give Up'));
      await tap(tester, find.text('Keep playing'));
      expect(watch.isRunning, isTrue);
      await tap(tester, find.text('Give Up'));
      await tap(tester, find.widgetWithText(TextButton, 'Give Up').last);
      expect(find.text('Close'), findsOneWidget);
      expect(watch.isRunning, isFalse);
    });
  }

  testWidgets('phone codes: the last answer stops the time', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PhoneCodesQuizPage(language: lang)),
    );
    await settle(tester);
    final watch = stopwatch(tester);
    for (final button in ['Next →', 'See Results']) {
      expect(watch.isRunning, isTrue);
      await tester.enterText(find.byType(TextField), 'France');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      if (button == 'See Results') expect(watch.isRunning, isFalse);
      await tap(tester, find.text(button));
    }
    expect(finalTime, findsOneWidget);
  });

  testWidgets('the profile shows the known times', (tester) async {
    SettingsService.language = lang;
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await settle(tester);
    expect(find.text('7/10'), findsNWidgets(2));
    expect(find.text('1:05'), findsOneWidget);
    expect(find.text('5/10 (50%)'), findsNWidgets(2));
    expect(find.text('1:02:03'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
