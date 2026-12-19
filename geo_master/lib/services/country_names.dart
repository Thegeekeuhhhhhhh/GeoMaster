import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/country_service.dart';

/// Finds the countries by the names a player can type.
class CountryNames {
  final Map<String, Country> _byTrimmedName = {};
  final Map<String, Country> _byShortName = {};
  final Map<String, Country> _byAlias = {};

  CountryNames(List<Country> countries, AppLanguage language) {
    for (final c in countries) {
      _byTrimmedName[c.trimmedName] = c;
      _byTrimmedName[Country.normalize(c.nameIn(language))] = c;
      for (final alias in c.aliases) {
        _byAlias[Country.normalize(alias)] = c;
      }
      if (c.shortName.isNotEmpty) {
        _byShortName[c.shortName] = c;
      }
    }

    for (final entry in CountryService.countryNames.entries) {
      final normalizedAlias = entry.key;
      final country = entry.value;

      if (countries.any((c) => c.cca2 == country.cca2)) {
        _byTrimmedName.putIfAbsent(normalizedAlias, () => country);
      }
    }
  }

  // All of these take a name that went through Country.normalize.
  Country? byName(String name) => _byTrimmedName[name] ?? _byShortName[name];
  Country? byAlias(String name) => _byAlias[name];
  Iterable<Country> startingWith(String start) => _byTrimmedName.entries
      .where((e) => e.key.startsWith(start))
      .map((e) => e.value);
}
