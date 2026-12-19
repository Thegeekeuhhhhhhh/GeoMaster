import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/choice_quiz.dart';

class USCapitalsQuizPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const USCapitalsQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  /// In the table too, but the question is about states.
  static const _notStates = {'AS', 'DC', 'GU', 'MP', 'PR', 'VI'};

  // The home page only opens the quiz once the states are loaded.
  static List<USState> askedStates() => USStatesService.memory!
      .where((state) => !_notStates.contains(state.id))
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    final states = askedStates();
    return ChoiceQuiz(
      quizType: 'us_capitals',
      title: l10n.usCapitalsTitle,
      instruction: l10n.usCapitalsQuestion,
      questions: states.map((state) => _question(state, states)),
      setup: setup,
      l10n: l10n,
    );
  }

  QuizQuestion _question(USState state, List<USState> states) {
    final choices = withWrongAnswers(
      state,
      states.where((other) => other != state),
      Random(),
    );
    return QuizQuestion(
      prompt: NamePrompt(state.name),
      labels: [for (final choice in choices) choice.capital],
      correctIndex: choices.indexOf(state),
    );
  }
}
