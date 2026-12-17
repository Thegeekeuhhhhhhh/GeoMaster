import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';

void main() {
  setUpAll(() {
    CountryService.memory = [
      for (final json in jsonDecode(
        File('../data/countries_data.json').readAsStringSync(),
      ))
        Country.fromJson(json),
    ];
  });

  for (final lang in AppLanguage.values) {
    testWidgets('the capitals quiz has its own texts (${lang.name})', (
      tester,
    ) async {
      final l10n = AppStrings.of(lang);
      await tester.pumpWidget(
        MaterialApp(home: CapitalsQuizPage(language: lang)),
      );
      expect(find.text(l10n.capitalsTitle), findsOneWidget);
      expect(find.text(l10n.capitalsQuestion), findsOneWidget);
      expect(find.text(l10n.quizTitle), findsNothing);
      expect(find.text(l10n.quizQuestion), findsNothing);
      // Shared by both quizzes.
      expect(
        l10n.next.toLowerCase(),
        isNot(matches('flag|drapeau|bandera|bandeira|флаг|国旗')),
      );
    });
  }
}
