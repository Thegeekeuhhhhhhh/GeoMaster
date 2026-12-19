import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/quiz_choices.dart';

void main() {
  final countries = [
    for (final json in jsonDecode(
      File('../data/countries_data.json').readAsStringSync(),
    ))
      Country.fromJson(json),
  ];
  final playable = countries.where((c) => c.isPlayable).toList();
  List<Country> only(List<String> codes) =>
      countries.where((c) => codes.contains(c.cca2)).toList();

  test('every question has 8 playable choices and one right answer', () {
    final random = Random(29);
    for (final answer in playable) {
      for (var i = 0; i < 20; i++) {
        final choices = buildChoices(answer, countries, random);
        expect(choices, hasLength(8));
        expect(choices.toSet(), hasLength(8));
        expect(choices, contains(answer));
        expect(choices.every((c) => c.isPlayable), isTrue);
        for (final lang in AppLanguage.values) {
          final capitals = choices.expand((c) => c.capitalIn(lang)).toList();
          expect(capitals.toSet(), hasLength(capitals.length));
        }
      }
    }
  });

  for (final pair in [
    ['IL', 'PS'],
    ['RO', 'TD'],
    ['ID', 'MC'],
  ]) {
    test('${pair.join(' and ')} are never offered together', () {
      final [a, b] = only(pair);
      expect(buildChoices(a, [a, b], Random(1)), [a]);
      expect(buildChoices(b, [a, b], Random(1)), [b]);
      // Not even as two wrong answers.
      final france = only(['FR']).single;
      expect(buildChoices(france, [a, b, france], Random(1)), hasLength(2));
    });
  }

  test('territories are never wrong answers', () {
    final norway = only(['NO']).single;
    final territories = only(['BV', 'SJ', 'NF', 'UM', 'MF']);
    expect(territories, hasLength(5));
    expect(buildChoices(norway, territories, Random(1)), [norway]);
  });
}
