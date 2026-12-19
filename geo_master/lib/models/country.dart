import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/continent.dart';

class Country {
  final String flagLink;
  final String countryName;
  final List<String> internetExtensions;
  final String cca3;
  final bool unMember;
  final List<String> capital;
  final List<String> borders;
  final double area;
  final String iddRoot;
  final List<String> iddSuffixes;
  final Map<String, String> translations;
  final String trimmedName;
  final String cca2;
  final String shortName;
  final Map<String, List<String>> capitalTranslations;
  final List<String> aliases;
  final int population;

  /// ISO 639-3 and ISO 4217 codes.
  final List<String> languages;
  final List<String> currencies;

  /// Null if the server doesn't send it yet.
  final Continent? continent;

  Country({
    required this.flagLink,
    required this.countryName,
    required this.internetExtensions,
    required this.cca3,
    required this.unMember,
    required this.capital,
    required this.borders,
    required this.area,
    required this.iddRoot,
    required this.iddSuffixes,
    required this.translations,
    required this.trimmedName,
    required this.cca2,
    required this.shortName,
    required this.capitalTranslations,
    required this.aliases,
    required this.population,
    required this.languages,
    required this.currencies,
    required this.continent,
  });

  static const _unObservers = {'PS', 'VA'};

  /// Whether the quizzes ask about this country.
  bool get isPlayable => unMember || _unObservers.contains(cca2);

  // iddSuffixes lists the area codes of these, or a code not in use (+379).
  static const _sharedCallingCodes = {
    'US': '+1',
    'RU': '+7',
    'KZ': '+7',
    'IT': '+39',
    'VA': '+39',
  };

  /// How the code is usually written: +33, or +1 268 for Antigua and Barbuda.
  String get callingCode =>
      _sharedCallingCodes[cca2] ??
      (iddRoot == '+1' && iddSuffixes.first.isNotEmpty
          ? '+1 ${iddSuffixes.first}'
          : '$iddRoot${iddSuffixes.first}');

  /// Whether phone numbers of this country start with [code]: those of
  /// Barbados start with its own +1 246, so also with +1.
  bool answersCallingCode(String code) => iddSuffixes.any(
    (suffix) => '$iddRoot$suffix'.startsWith(code.replaceAll(' ', '')),
  );

  String nameIn(AppLanguage lang) {
    if (lang == AppLanguage.english) {
      return countryName;
    }
    return translations[lang.translationKey] ?? countryName;
  }

  List<String> capitalIn(AppLanguage lang) =>
      capitalTranslations[lang.translationKey] ?? capital;

  factory Country.fromJson(Map<String, dynamic> json) {
    final translationsMap = (json['translations'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, value.toString()),
    );

    final Map<String, List<String>> croppedTranslations = {};
    for (final value in translationsMap.values) {
      final normalized = Country.normalize(value);

      if (normalized.isEmpty) continue;

      croppedTranslations.putIfAbsent(normalized[0], () => []);
      croppedTranslations[normalized[0]]!.add(normalized);
    }

    return Country(
      flagLink: json['flagLink'] as String,
      countryName: json['countryName'] as String,
      internetExtensions: List<String>.from(json['internetExtensions']),
      cca3: json['cca3'] as String,
      unMember: json['unMember'] as bool,
      capital: List<String>.from(json['capital']),
      borders: List<String>.from(json['borders']),
      area: (json['area'] as num).toDouble(),
      iddRoot: json['iddRoot'] as String,
      iddSuffixes: List<String>.from(json['iddSuffixes']),
      translations: translationsMap,
      trimmedName: Country.normalize(json['countryName'] as String),
      cca2: json['cca2'] as String,
      shortName: Country.normalize((json['shortName'] ?? '') as String),
      capitalTranslations: (json['capitalTranslations'] as Map<String, dynamic>)
          .map((key, value) => MapEntry(key, List<String>.from(value))),
      aliases: List<String>.from(json['aliases']),
      population: (json['population'] as num).toInt(),
      languages: List<String>.from(json['languages']),
      currencies: List<String>.from(json['currencies']),
      continent: Continent.values
          .where((c) => c.key == json['continent'])
          .firstOrNull,
    );
  }

  Map<String, dynamic> toJson() => {
    'flagLink': flagLink,
    'countryName': countryName,
    'internetExtensions': internetExtensions,
    'cca3': cca3,
    'unMember': unMember,
    'capital': capital,
    'borders': borders,
    'area': area,
    'iddRoot': iddRoot,
    'iddSuffixes': iddSuffixes,
    'translations': translations,
    'cca2': cca2,
    'shortName': shortName,
    'capitalTranslations': capitalTranslations,
    'aliases': aliases,
    'population': population,
    'languages': languages,
    'currencies': currencies,
    'continent': continent?.key,
  };

  static String normalize(String input) {
    const accents = 'àáâãäåèéêëìíîïòóôõöùúûüýÿñçё';
    const replacements = 'aaaaaaeeeeiiiiooooouuuuyyncе';
    var result = input.toLowerCase();

    for (var i = 0; i < accents.length; i++) {
      result = result.replaceAll(accents[i], replacements[i]);
    }

    return result.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
  }
}
