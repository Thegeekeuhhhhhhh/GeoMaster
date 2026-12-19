import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/neighbours_quiz_page.dart';
import 'package:geo_master/pages/us_capitals_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/choice_quiz.dart';

void main() {
  const lang = AppLanguage.english;
  List<dynamic> load(String table) =>
      jsonDecode(File('../data/$table.json').readAsStringSync()) as List;

  setUpAll(() {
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

  /// Every question of the quiz, by the name in its prompt.
  Future<Map<String, QuizQuestion>> questionsOf(
    WidgetTester tester,
    Widget page,
    String quizType,
  ) async {
    await tester.pumpWidget(MaterialApp(home: page));
    final quiz = tester.widget<ChoiceQuiz>(find.byType(ChoiceQuiz));
    expect(quiz.quizType, quizType);
    return {for (final q in quiz.questions) (q.prompt as NamePrompt).name: q};
  }

  testWidgets('neighbours: one choice borders the country, 7 do not', (
    tester,
  ) async {
    final playable = {
      for (final c in CountryService.memory!)
        if (c.isPlayable) c.countryName: c,
    };
    bool border(Country a, Country b) =>
        a.borders.contains(b.cca3) || b.borders.contains(a.cca3);

    for (var i = 0; i < 20; i++) {
      final questions = await questionsOf(
        tester,
        const NeighboursQuizPage(language: lang),
        'neighbours',
      );
      // 195 playable countries, 39 of them without a border.
      expect(questions, hasLength(156));
      expect(questions.keys, isNot(contains('Japan')));
      for (final MapEntry(key: name, value: question) in questions.entries) {
        final country = playable[name]!;
        final choices = [for (final label in question.labels) playable[label]!];
        expect(choices.toSet(), hasLength(8));
        expect(choices, isNot(contains(country)));
        expect(choices.where((c) => border(c, country)), [
          choices[question.correctIndex],
        ], reason: name);
      }
      // Both border it, through Guiana.
      expect(questions['France']!.labels, isNot(contains('Brazil')));
      expect(questions['France']!.labels, isNot(contains('Suriname')));
    }
  });

  testWidgets('US capitals: the 50 states, with 8 different capitals', (
    tester,
  ) async {
    final questions = await questionsOf(
      tester,
      const USCapitalsQuizPage(language: lang),
      'us_capitals',
    );
    final capitals = {
      for (final s in USStatesService.memory!) s.name: s.capital,
    };
    expect(questions, hasLength(50));
    for (final MapEntry(key: name, value: question) in questions.entries) {
      expect(question.labels.toSet(), hasLength(8));
      expect(question.labels[question.correctIndex], capitals[name]);
      expect(question.labels, isNot(contains('Washington, D.C.')));
      expect(question.labels, isNot(contains('San Juan')));
    }
  });
}
