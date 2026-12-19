import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';

class CapitalsQuizPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const CapitalsQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    // The home page only opens the quiz once the countries are loaded.
    final countries = CountryService.memory!
        .where((c) => setup.includes(c) && c.capital.isNotEmpty)
        .toList();
    final isTyped = setup.mode == GameMode.type;
    return ChoiceQuiz(
      quizType: isTyped ? 'capitals_typed' : 'capitals',
      title: l10n.capitalsTitle,
      instruction: l10n.capitalsQuestion,
      questions: countries.map((c) => _question(c, countries)),
      setup: setup,
      typed: !isTyped
          ? null
          : TypedAnswers(
              label: l10n.capitalName,
              known: spellings(CountryService.memory!.expand(capitalNames)),
              unknownMessage: l10n.unknownCapital,
            ),
      l10n: l10n,
    );
  }

  QuizQuestion _question(Country country, List<Country> countries) {
    final choices = buildChoices(country, countries, Random());
    return QuizQuestion(
      prompt: NamePrompt(country.nameIn(language)),
      labels: [for (final c in choices) c.capitalIn(language).join(', ')],
      correctIndex: choices.indexOf(country),
      accepted: spellings(capitalNames(country)),
    );
  }
}
