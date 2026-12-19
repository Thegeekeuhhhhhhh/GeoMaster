import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';

class NeighboursQuizPage extends StatelessWidget {
  final AppLanguage language;
  const NeighboursQuizPage({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    // The home page only opens the quiz once the countries are loaded.
    final countries = CountryService.memory!
        .where((c) => c.isPlayable)
        .toList();
    return ChoiceQuiz(
      quizType: 'neighbours',
      title: l10n.neighboursTitle,
      instruction: l10n.neighboursQuestion,
      questions: countries
          .where((c) => countries.any((other) => areNeighbours(c, other)))
          .map((c) => _question(c, countries)),
      l10n: l10n,
    );
  }

  QuizQuestion _question(Country country, List<Country> countries) {
    final random = Random();
    final neighbours = countries
        .where((c) => areNeighbours(c, country))
        .toList();
    final answer = neighbours[random.nextInt(neighbours.length)];
    final choices = withWrongAnswers(
      answer,
      countries.where((c) => c != country && !mayBeNeighbours(c, country)),
      random,
    );
    return QuizQuestion(
      prompt: NamePrompt(country.nameIn(language)),
      labels: [for (final c in choices) c.nameIn(language)],
      correctIndex: choices.indexOf(answer),
    );
  }
}
