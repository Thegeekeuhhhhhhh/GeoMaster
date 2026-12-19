import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/locate_quiz.dart';
import 'package:geo_master/widgets/us_map.dart';

/// The US States quiz where the player clicks the state asked.
class LocateStatesPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const LocateStatesPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  static const _notOnMap = {'AS', 'GU', 'MP', 'PR', 'VI'};

  // The home page only opens the quiz once the states are loaded.
  static List<USState> askedStates() => USStatesService.memory!
      .where((state) => !_notOnMap.contains(state.id))
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    final names = {for (final state in askedStates()) state.id: state.name};
    return LocateQuiz(
      quizType: 'states_map',
      title: l10n.usTitle,
      instruction: l10n.findState,
      questions: [
        for (final MapEntry(key: id, value: name) in names.entries)
          LocateQuestion(prompt: name, answers: [id]),
      ],
      setup: setup,
      mapAsset: UsMap.asset,
      buildMap: (raw, theme) => UsMap(raw, theme.brightness),
      mapLabel: l10n.usMap,
      nameOf: (id) => names[id]!,
      l10n: l10n,
    );
  }
}
