import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';

class NeighboursQuizPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const NeighboursQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  // The home page only opens the quiz once the countries are loaded.
  static List<Country> _playable() =>
      CountryService.memory!.where((c) => c.isPlayable).toList();

  /// Islands have no neighbour.
  static List<Country> askedCountries() {
    final countries = _playable();
    return countries
        .where((c) => countries.any((other) => areNeighbours(c, other)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    final countries = _playable();
    return ChoiceQuiz(
      quizType: 'neighbours',
      title: l10n.neighboursTitle,
      instruction: l10n.neighboursQuestion,
      questions: askedCountries().map((c) => _question(c, countries)),
      setup: setup,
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
