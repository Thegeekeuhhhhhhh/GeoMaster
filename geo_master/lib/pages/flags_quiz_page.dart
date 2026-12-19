import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_names.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/game_icon.dart';

class FlagsQuizPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const FlagsQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    // The home page only opens the quiz once the countries are loaded.
    final countries = CountryService.memory!.where(setup.includes).toList();
    final playable = CountryService.memory!.where((c) => c.isPlayable).toList();
    final names = CountryNames(playable, language);
    final isTyped = setup.mode == GameMode.type;
    return ChoiceQuiz(
      quizType: isTyped ? 'flags_typed' : 'flags',
      title: l10n.quizTitle,
      instruction: l10n.quizQuestion,
      questions: countries.map(
        (c) => _question(c, countries, {
          for (final other in playable)
            if (haveSameFlag(c, other)) ...names.namesOf(other),
        }),
      ),
      setup: setup,
      typed: !isTyped
          ? null
          : TypedAnswers(
              label: l10n.countryName,
              known: {for (final c in playable) ...names.namesOf(c)},
              unknownMessage: l10n.unknownCountry,
            ),
      l10n: l10n,
    );
  }

  QuizQuestion _question(
    Country country,
    List<Country> countries,
    Set<String> accepted,
  ) {
    final choices = buildChoices(country, countries, Random());
    return QuizQuestion(
      prompt: _FlagPrompt(
        country.flagLink,
        label: AppStrings.of(language).quizQuestion,
      ),
      labels: [for (final c in choices) c.nameIn(language)],
      correctIndex: choices.indexOf(country),
      accepted: accepted,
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
