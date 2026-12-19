import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/game_icon.dart';

class FlagsQuizPage extends StatelessWidget {
  final AppLanguage language;
  const FlagsQuizPage({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    return ChoiceQuiz(
      quizType: 'flags',
      title: l10n.quizTitle,
      instruction: l10n.quizQuestion,
      // The home page only opens the quiz once the countries are loaded.
      questions: CountryService.memory!
          .where((c) => c.isPlayable)
          .map(_question),
      l10n: l10n,
    );
  }

  QuizQuestion _question(Country country) {
    final choices = buildChoices(country, CountryService.memory!, Random());
    return QuizQuestion(
      prompt: _FlagPrompt(
        country.flagLink,
        label: AppStrings.of(language).quizQuestion,
      ),
      labels: [for (final c in choices) c.nameIn(language)],
      correctIndex: choices.indexOf(country),
    );
  }
}

class _FlagPrompt extends StatelessWidget {
  final String link;
  final String label;

  const _FlagPrompt(this.link, {required this.label});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 180,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.network(
        link,
        semanticLabel: label,
        fit: BoxFit.contain,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, _, _) =>
            const Center(child: GameIcon('flags', height: 72)),
      ),
    ),
  );
}
