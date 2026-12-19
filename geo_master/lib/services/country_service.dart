import 'package:geo_master/models/country.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geo_master/services/cached_table.dart';

class CountryService {
  static const _cacheKey = 'countries_cache_v3';
  static const _tsKey = 'countries_cache_timestamp';

  static List<Country>? memory;
  static Map<String, Country> countryNames = {};

  static Future<List<Country>> fetchAll() async {
    if (memory != null) {
      return memory!;
    }

    memory = _indexNames(
      await fetchCachedTable(
        'countries_data',
        cacheKey: _cacheKey,
        timestampKey: _tsKey,
        fromJson: Country.fromJson,
      ),
    );
    return memory!;
  }

  static List<Country> _indexNames(List<Country> countries) {
    // countries.sort((a, b) => a.countryName.compareTo(b.countryName));
    countries.forEach((country) {
      country.translations.entries
          .map((elt) => elt.value)
          .toList()
          .forEach((name) => countryNames[Country.normalize(name)] = country);
    });
    return countries;
  }

  static Future<void> clearCache() async {
    memory = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
    await prefs.remove(_tsKey);
  }
}
