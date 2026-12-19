import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/quiz_results.dart';

void main() {
  /// Every new reading of the questions changes the wrong answer.
  var reading = 0;
  Iterable<QuizQuestion> questions() sync* {
    reading++;
    for (final name in ['France', 'Japan', 'Peru']) {
      yield QuizQuestion(
        prompt: NamePrompt(name),
        labels: ['right $name', 'wrong $name $reading'],
        correctIndex: 0,
      );
    }
  }

  final notSaved = find.text('Practice game: your score is not saved.');

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    QuizSetup setup = const QuizSetup(),
  }) async {
    reading = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ChoiceQuiz(
                  quizType: 'flags',
                  title: 'Quiz',
                  instruction: 'Which one?',
                  questions: questions(),
                  l10n: AppStrings.of(AppLanguage.english),
                  setup: setup,
                ),
              ),
            ),
            child: const Text('Home'),
          ),
        ),
      ),
    );
    await tap(tester, 'Home');
  }

  /// Answers every question, wrong for the [wrong] ones. Returns their order.
  Future<List<String>> play(
    WidgetTester tester, {
    Set<String> wrong = const {},
  }) async {
    final asked = <String>[];
    while (true) {
      final name = tester.widget<NamePrompt>(find.byType(NamePrompt)).name;
      asked.add(name);
      tester
          .widget<AnswerChoices>(find.byType(AnswerChoices))
          .onSelected(wrong.contains(name) ? 1 : 0);
      await tester.pumpAndSettle();
      if (find.text('Next →').evaluate().isEmpty) break;
      await tap(tester, 'Next →');
    }
    await tap(tester, 'See Results');
    return asked;
  }

  testWidgets('shows the mistakes, then practices them without saving', (
    tester,
  ) async {
    await open(tester);
    await play(tester, wrong: {'France', 'Peru'});
    await tap(tester, 'Continue');
    await tap(tester, 'Skip for now');
    expect(find.text('You scored 1 out of 3'), findsOneWidget);
    expect(notSaved, findsNothing);
    expect(find.text('Your answer: wrong France 1'), findsOneWidget);
    expect(find.text('Correct answer: right France'), findsOneWidget);
    expect(find.text('Your answer: wrong Peru 1'), findsOneWidget);
    expect(find.textContaining('Japan'), findsNothing);

    // Straight to the results: no score dialog, no sign-in sheet.
    await tap(tester, 'Practice my mistakes');
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
    expect(await play(tester, wrong: {'Peru'}), hasLength(2));
    expect(find.text('You scored 1 out of 2'), findsOneWidget);
    expect(notSaved, findsOneWidget);
    expect(find.textContaining('France'), findsNothing);

    await tap(tester, 'Practice my mistakes');
    expect(await play(tester), ['Peru']);
    expect(find.text('Perfect score!'), findsOneWidget);
    expect(find.text('Practice my mistakes'), findsNothing);

    // A real game again, with new choices and a score to save.
    await tap(tester, 'Play Again');
    expect(find.textContaining(RegExp(r'^wrong .* 2$')), findsOneWidget);
    expect(await play(tester), hasLength(3));
    expect(find.text('Continue'), findsOneWidget);
    await tap(tester, 'Continue');
    expect(find.text('Skip for now'), findsOneWidget);
  });

  testWidgets('a game with options keeps them and is never saved', (
    tester,
  ) async {
    await open(tester, setup: const QuizSetup(questionCount: 2));
    for (var game = 0; game < 2; game++) {
      expect(await play(tester), hasLength(2));
      expect(find.byType(QuizResults), findsOneWidget);
      expect(notSaved, findsOneWidget);
      await tap(tester, 'Play Again');
    }
    await play(tester);
    await tap(tester, 'Back to Home');
    expect(find.byType(ChoiceQuiz), findsNothing);
  });

  testWidgets('the results open at the top after a scrolled question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, setup: const QuizSetup(questionCount: null));
    await play(tester, wrong: {'France', 'Japan', 'Peru'});
    expect(tester.getTopLeft(find.text('Quiz Complete!')).dy, lessThan(100));
    await tap(tester, 'Practice my mistakes');
    expect(tester.getTopLeft(find.byType(NamePrompt)).dy, lessThan(200));
  });

  testWidgets('a flag answered wrong fits in the results', (tester) async {
    final json = jsonDecode(
      File('../data/countries_data.json').readAsStringSync(),
    );
    CountryService.memory = [for (final c in json) Country.fromJson(c)];
    await tester.pumpWidget(
      const MaterialApp(home: FlagsQuizPage(language: AppLanguage.english)),
    );
    final flag = tester
        .widget<ChoiceQuiz>(find.byType(ChoiceQuiz))
        .questions
        .first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizResults(
            score: 0,
            total: 1,
            time: Duration.zero,
            mistakes: [(flag, (flag.correctIndex + 1) % 8)],
            practice: false,
            onPlayAgain: () {},
            onPracticeMistakes: () {},
            l10n: AppStrings.of(AppLanguage.english),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byWidget(flag.prompt)).height, 96);
  });
}
