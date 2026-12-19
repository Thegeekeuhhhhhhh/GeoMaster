import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';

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
        find.text('スコア: $expectedScore / 195'),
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
    expect(find.text('スコア: 4 / 195'), findsOneWidget);
    await type('Ukraine', 5);
  });

  test('193 UN members and 2 observers are playable', () {
    final playable = countries.where((c) => c.isPlayable);
    expect(countries.where((c) => c.unMember), hasLength(193));
    expect(playable, hasLength(195));
    expect(byCode('GW').unMember, isTrue);
    expect(
      playable.where((c) => !c.unMember).map((c) => c.cca2),
      unorderedEquals(['PS', 'VA']),
    );
  });

  for (final lang in AppLanguage.values) {
    testWidgets('new countries can be typed and colored (${lang.name})', (
      tester,
    ) async {
      CountryService.memory = countries;
      // A load left unfinished by an earlier test would never complete.
      rootBundle.clear();
      final added = ['GW', 'PS', 'VA'].map(byCode);
      final answers = [
        for (final c in added) ...[c.nameIn(lang), ...c.aliases],
      ];
      for (final answer in answers) {
        await tester.pumpWidget(
          MaterialApp(
            home: CountriesMapPage(key: UniqueKey(), language: lang),
          ),
        );
        await tester.enterText(find.byType(TextField), answer);
        await tester.pump();
        expect(
          find.text('${AppStrings.of(lang).score}: 1 / 195'),
          findsOneWidget,
          reason: answer,
        );
      }

      await tester.pumpWidget(
        MaterialApp(
          home: CountriesMapPage(key: UniqueKey(), language: lang),
        ),
      );
      // The map is decoded in an isolate, which needs real time.
      while (find.byType(SvgPicture).evaluate().isEmpty) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      String map() =>
          (tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
                  as SvgStringLoader)
              .provideSvg(null);
      for (final c in added) {
        final green = 'id="${c.cca2}" fill="#22c55e"';
        expect(map(), isNot(contains(green)));
        await tester.enterText(find.byType(TextField), c.nameIn(lang));
        await tester.pump();
        expect(map(), contains(green));
      }
      final dots = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<SmallCountryDotPainter>()
          .single;
      expect(dots.dotPositions.keys, containsAll(['PS', 'VA']));
      expect(dots.correctCodes, {'gw', 'ps', 'va'});
    });
  }
}
