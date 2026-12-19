import 'dart:math';

import 'package:geo_master/models/country.dart';

/// The flags that differ only by a shade or a ratio on flagcdn's 320px images.
const _lookalikeFlags = [
  {'RO', 'TD'},
  {'ID', 'MC'},
];

Set<String> capitalNames(Country country) => {
  ...country.capital,
  for (final names in country.capitalTranslations.values) ...names,
};

bool haveSameFlag(Country a, Country b) =>
    a.cca3 == b.cca3 ||
    _lookalikeFlags.any((pair) => pair.containsAll([a.cca2, b.cca2]));

/// The ways to type these names, as written by [Country.normalize]: also
/// "Washington" for "Washington, D.C.", and "St. Paul" or "Saint Paul".
Set<String> spellings(Iterable<String> names) => {
  for (final name in names)
    for (final short in {name, name.split(',').first})
      for (final spelling in {
        short,
        short.replaceFirst(RegExp(r'^St\. '), 'Saint '),
        short.replaceFirst(RegExp(r'^Saint[ -]'), 'St '),
      })
        Country.normalize(spelling),
};

/// Whether [a] and [b] could both be right for the same flag or capital.
bool _areAmbiguous(Country a, Country b) =>
    haveSameFlag(a, b) ||
    capitalNames(a).intersection(capitalNames(b)).isNotEmpty;

/// Up to 8 playable countries in random order: [answer] and wrong answers,
/// with no two of them sharing a flag or a capital.
List<Country> buildChoices(
  Country answer,
  List<Country> countries,
  Random random,
) {
  final choices = [answer];
  final others = countries.where((c) => c.isPlayable).toList()..shuffle(random);
  for (final other in others) {
    if (choices.length == 8) break;
    if (!choices.any((choice) => _areAmbiguous(choice, other))) {
      choices.add(other);
    }
  }
  return choices..shuffle(random);
}

/// Borders missing from the data: overseas land, or a disputed territory.
const _otherBorders = [
  {'FR', 'BR'},
  {'FR', 'SR'},
  {'FR', 'NL'},
  {'GB', 'ES'},
  {'GB', 'CY'},
  {'DK', 'CA'},
  {'MA', 'MR'},
  {'RS', 'AL'},
];

bool areNeighbours(Country a, Country b) =>
    a.borders.contains(b.cca3) || b.borders.contains(a.cca3);

/// Whether the player could argue that [a] and [b] share a border.
bool mayBeNeighbours(Country a, Country b) =>
    areNeighbours(a, b) ||
    _otherBorders.any((pair) => pair.containsAll([a.cca2, b.cca2]));

/// [answer] and up to 7 of the [wrong] answers, in random order.
List<T> withWrongAnswers<T>(T answer, Iterable<T> wrong, Random random) =>
    [answer, ...(wrong.toList()..shuffle(random)).take(7)]..shuffle(random);
