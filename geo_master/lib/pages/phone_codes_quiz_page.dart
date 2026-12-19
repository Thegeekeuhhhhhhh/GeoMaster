import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_names.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/locate_quiz.dart';
import 'package:geo_master/widgets/world_map.dart';

class PhoneCodesQuizPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const PhoneCodesQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  /// Each code once, even when several countries share it.
  static Set<String> askedCodes() => {
    for (final c in CountryService.memory!)
      if (c.isPlayable) c.callingCode,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    // The home page only opens the quiz once the countries are loaded.
    final countries = {
      for (final c in CountryService.memory!)
        if (c.isPlayable) c.cca2: c,
    };
    final names = CountryNames(countries.values.toList(), language);
    return LocateQuiz(
      quizType: 'phone_codes',
      title: l10n.phoneCodesTitle,
      instruction: l10n.phoneCodesQuestion,
      questions: [
        for (final code in askedCodes())
          LocateQuestion(
            prompt: code,
            answers: [
              for (final c in countries.values)
                if (c.callingCode == code) c.cca2,
            ],
            accepts: (cca2) => countries[cca2]!.answersCallingCode(code),
          ),
      ],
      setup: setup,
      mapAsset: WorldMap.asset,
      buildMap: (raw, theme) =>
          WorldMap(raw, countries.values.toList(), theme.colorScheme),
      mapLabel: l10n.worldMap,
      dotsLabel: l10n.smallCountry,
      nameOf: (code) => countries[code]!.nameIn(language),
      findName: (text) => names.find(text)?.cca2,
      l10n: l10n,
    );
  }
}
