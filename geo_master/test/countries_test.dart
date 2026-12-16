import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/services/country_service.dart';

void main() {
  final countries =
      (jsonDecode(File('../data/countries_data.json').readAsStringSync())
              as List)
          .map((json) => Country.fromJson(json))
          .toList();
  Country byCode(String code) => countries.firstWhere((c) => c.cca2 == code);

  test('every country is translated and survives the cache', () {
    for (final original in countries) {
      final c = Country.fromJson(jsonDecode(jsonEncode(original.toJson())));
      for (final lang in AppLanguage.values) {
        if (lang == AppLanguage.english) continue;
        expect(c.translations, contains(lang.translationKey), reason: c.cca2);
        if (c.capital.isEmpty) continue;
        expect(
          c.capitalTranslations[lang.translationKey],
          hasLength(c.capital.length),
          reason: c.cca2,
        );
      }
      expect(c.aliases, original.aliases);
    }
    expect(byCode('JP').capitalIn(AppLanguage.russian), ['Токио']);
  });

  test('normalize keeps non-Latin letters', () {
    expect(Country.normalize("Côte d'Ivoire"), 'cotedivoire');
    expect(Country.normalize('Соединённые Штаты'), 'соединенныештаты');
    expect(Country.normalize('トリニダード・トバゴ'), 'トリニダードトバゴ');
  });

  testWidgets('map quiz accepts names, aliases and ambiguous shortcuts', (
    tester,
  ) async {
    CountryService.memory = countries;
    await tester.pumpWidget(
      const MaterialApp(home: CountriesMapPage(language: AppLanguage.japanese)),
    );
    Future<void> type(String text, int expectedScore) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      expect(
        find.text('Score: $expectedScore / 192'),
        findsOneWidget,
        reason: text,
      );
    }

    await type('', 0);
    await type('フランス', 1);
    await type('rdc', 2);
    await type('USA', 3);
    await type('uk', 3); // could still become "ukraine"
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Score: 4 / 192'), findsOneWidget);
    await type('Ukraine', 5);
  });
}
