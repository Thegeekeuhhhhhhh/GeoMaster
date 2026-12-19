import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/quiz_results.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whole games with the real data. The right answers are read from the data,
/// not from the quiz.
void main() {
  const lang = AppLanguage.english;
  final l10n = AppStrings.of(lang);
  final sent = <Map<String, dynamic>>[];
  late List<Country> countries;

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/sign-in/email')) {
      return http.Response(
        '{"user":{"id":"u","email":"a@b.c"},"token":"t"}',
        200,
      );
    }
    if (path.contains('/token')) return http.Response('{"token":"x"}', 200);
    if (path.endsWith('/score_history')) sent.add(jsonDecode(request.body));
    return http.Response('[]', 200, request: request);
  }

  List<dynamic> load(String table) =>
      jsonDecode(File('../data/$table.json').readAsStringSync());

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await AuthService.signInWithEmail('a@b.c', 'password');
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));

    countries = [
      for (final json in load('countries_data')) Country.fromJson(json),
    ];
    CountryService.memory = countries;
    USStatesService.memory = [
      for (final json in load('us_states_data'))
        USState.fromJson({
          ...json,
          'population': (json['population'] as num).toDouble(),
        }),
    ];
  });

  setUp(sent.clear);

  /// The maps show a spinner forever in tests, so pumpAndSettle can't be used.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  void expectSaved(String quizType, int score, int total) {
    expect(sent, hasLength(1));
    expect(sent.single, containsPair('quiz_type', quizType));
    expect(sent.single, containsPair('score', score));
    expect(sent.single, containsPair('total', total));
  }

  String flagAnswer(WidgetTester tester) {
    final image = tester.widget<Image>(
      find.descendant(
        of: find.byType(ChoiceQuiz),
        matching: find.byType(Image),
      ),
    );
    final url = (image.image as NetworkImage).url;
    return countries.singleWhere((c) => c.flagLink == url).nameIn(lang);
  }

  String capitalAnswer(WidgetTester tester) {
    final name = tester.widget<NamePrompt>(find.byType(NamePrompt)).name;
    return countries
        .singleWhere((c) => c.nameIn(lang) == name)
        .capitalIn(lang)
        .join(', ');
  }

  final quizzes = <String, (Widget, String Function(WidgetTester))>{
    'flags': (const FlagsQuizPage(language: lang), flagAnswer),
    'capitals': (const CapitalsQuizPage(language: lang), capitalAnswer),
  };

  for (final MapEntry(key: type, value: (quiz, answerOf)) in quizzes.entries) {
    testWidgets('$type: 20 questions with 5 mistakes give 15', (tester) async {
      await tester.pumpWidget(MaterialApp(home: quiz));
      for (var question = 1; question <= 20; question++) {
        expect(find.text('$question / 20'), findsOneWidget);
        final right = answerOf(tester);
        final labels = tester
            .widget<AnswerChoices>(find.byType(AnswerChoices))
            .labels;
        expect(labels, contains(right));
        final answer = question % 4 == 0
            ? labels.firstWhere((label) => label != right)
            : right;
        await tap(
          tester,
          find.descendant(
            of: find.byType(AnswerChoices),
            matching: find.text(answer),
          ),
        );
        expect(find.text('Score: ${question - question ~/ 4}'), findsOneWidget);
        await tap(
          tester,
          find.text(question < 20 ? l10n.next : l10n.seeResults),
        );
      }
      await settle(tester);
      expect(find.textContaining('15 out of 20'), findsOneWidget);
      await tap(tester, find.text('Continue'));
      await settle(tester);
      expect(
        tester.widget<QuizResults>(find.byType(QuizResults)).mistakes,
        hasLength(5),
      );
      expectSaved(type, 15, 20);
    });
  }

  group('US States', () {
    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: USStatesQuizPage(language: lang)),
      );
      await settle(tester);
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
    }

    String typed(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).controller!.text;

    testWidgets('only a whole state name counts, and only once', (
      tester,
    ) async {
      await open(tester);
      for (final (text, score) in const [
        ('Virgini', 0),
        ('Atlantis', 0),
        ('  wEsT virginia ', 1),
        ('Virginia', 2),
        ('Virginia', 2),
        ('washington dc', 3),
        ('Washington', 4),
      ]) {
        await type(tester, text);
        expect(
          find.textContaining('Score: $score / 56'),
          findsOneWidget,
          reason: text,
        );
      }
      expect(typed(tester), isEmpty);
      await type(tester, 'Texa');
      expect(typed(tester), 'Texa');
      expect(sent, isEmpty);
    });

    testWidgets('giving up saves what was found', (tester) async {
      await open(tester);
      await type(tester, 'Texas');
      await type(tester, 'Ohio');
      await tap(tester, find.text('Give Up'));
      await settle(tester);
      await tap(tester, find.widgetWithText(TextButton, 'Give Up').last);
      await settle(tester);
      await tap(tester, find.text('Close'));
      await settle(tester);
      await tap(tester, find.text('See Results'));
      await settle(tester);
      expect(find.textContaining('2 out of 56'), findsOneWidget);
      await tap(tester, find.text('Continue'));
      await settle(tester);
      expectSaved('states', 2, 56);
    });

    testWidgets('the 56 names complete the map', (tester) async {
      await open(tester);
      for (final state in load('us_states_data')) {
        expect(find.text('Continue'), findsNothing);
        await type(tester, state['name']);
      }
      await settle(tester);
      expect(find.textContaining('56 out of 56'), findsOneWidget);
      await tap(tester, find.text('Continue'));
      await settle(tester);
      expectSaved('states', 56, 56);
    });
  });
}
