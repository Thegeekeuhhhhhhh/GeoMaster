import 'dart:convert';
import 'package:geo_master/models/country.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geo_master/services/database.dart';

class CountryService {
  static const _cacheKey = 'countries_cache_v3';
  static const _cacheTtl = Duration(days: 2);
  static const _tsKey = 'countries_cache_timestamp';

  static List<Country>? memory;
  static Map<String, Country> countryNames = {};

  static Future<List<Country>> fetchAll() async {
    if (memory != null) {
      return memory!;
    }

    final prefs = await SharedPreferences.getInstance();

    final ts = prefs.getInt(_tsKey);
    if (ts != null) {
      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(ts),
      );
      if (age < _cacheTtl) {
        final raw = prefs.getString(_cacheKey);
        if (raw != null) {
          memory = _parse(jsonDecode(raw) as List<dynamic>);
          return memory!;
        }
      }
    }

    final data = await Database.client
        .from("countries_data")
        .select("*")
        .withConverter((list) {
          return (list as List).map((json) {
            try {
              return Country.fromJson(json as Map<String, dynamic>);
            } catch (e) {
              throw Exception("Parse error: $e\nRow: $json");
            }
          }).toList();
        });

    await prefs.setString(
      _cacheKey,
      jsonEncode(data.map((elt) => elt.toJson()).toList()),
    );
    await prefs.setInt(_tsKey, DateTime.now().millisecondsSinceEpoch);

    memory = _indexNames(data);
    return memory!;
  }

  static List<Country> _parse(List<dynamic> data) {
    return _indexNames(
      data
          .map((json) => Country.fromJson(json as Map<String, dynamic>))
          .toList(),
    );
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
