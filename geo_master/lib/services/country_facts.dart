import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';

/// What the database doesn't have: the names of the languages and currencies
/// (from Unicode CLDR), and where the countries are (from mledoze/countries).
class CountryFacts {
  static const asset = 'assets/facts.json';

  final Map<String, dynamic> _coordinates;
  final Map<String, dynamic> _names;

  CountryFacts(String json, AppLanguage language)
    : this._(jsonDecode(json) as Map<String, dynamic>, language);

  CountryFacts._(Map<String, dynamic> json, AppLanguage language)
    : _coordinates = json['coordinates'],
      _names = json['names'][language.localeCode];

  static Future<CountryFacts> load(AppLanguage language) async =>
      CountryFacts(await rootBundle.loadString(asset), language);

  /// Without the few languages that have no translated name.
  List<String> languagesOf(Country country) => [
    for (final code in country.languages) ?_names['languages'][code] as String?,
  ];

  List<String> currenciesOf(Country country) => [
    for (final code in country.currencies)
      ?_names['currencies'][code] as String?,
  ];

  (double, double) _radians(Country country) {
    final [latitude, longitude] = _coordinates[country.cca2] as List;
    return (latitude * pi / 180, longitude * pi / 180);
  }

  /// Between the centers of the countries.
  int kilometersBetween(Country a, Country b) {
    final (latA, lonA) = _radians(a);
    final (latB, lonB) = _radians(b);
    final h =
        pow(sin((latB - latA) / 2), 2) +
        cos(latA) * cos(latB) * pow(sin((lonB - lonA) / 2), 2);
    return (2 * 6371 * asin(sqrt(h))).round();
  }

  /// The way to go from [a] to [b]: 0 for north, 1 for north-east, ... 7.
  int directionFrom(Country a, Country b) {
    final (latA, lonA) = _radians(a);
    final (latB, lonB) = _radians(b);
    final angle = atan2(
      sin(lonB - lonA) * cos(latB),
      cos(latA) * sin(latB) - sin(latA) * cos(latB) * cos(lonB - lonA),
    );
    return (angle / (pi / 4)).round() % 8;
  }
}
