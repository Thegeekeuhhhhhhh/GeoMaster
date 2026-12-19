import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/locate_quiz.dart';
import 'package:geo_master/widgets/world_map.dart';

/// The Countries quiz where the player clicks the country asked.
class LocateCountriesPage extends StatelessWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const LocateCountriesPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(language);
    // The home page only opens the quiz once the countries are loaded.
    final countries = {
      for (final c in CountryService.memory!)
        if (setup.includes(c)) c.cca2: c,
    };
    return LocateQuiz(
      quizType: 'countries_map',
      title: l10n.continents[setup.continent] ?? l10n.mapGuessTitle,
      instruction: l10n.findCountry,
      questions: [
        for (final c in countries.values)
          LocateQuestion(prompt: c.nameIn(language), answers: [c.cca2]),
      ],
      setup: setup,
      mapAsset: WorldMap.asset,
      buildMap: (raw, theme) =>
          WorldMap(raw, countries.values.toList(), theme.colorScheme),
      mapLabel: l10n.worldMap,
      dotsLabel: l10n.smallCountry,
      nameOf: (code) => countries[code]!.nameIn(language),
      l10n: l10n,
    );
  }
}
