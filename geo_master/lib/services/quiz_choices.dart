import 'dart:math';

import 'package:geo_master/models/country.dart';

/// The flags that differ only by a shade or a ratio on flagcdn's 320px images.
const _lookalikeFlags = [
  {'RO', 'TD'},
  {'ID', 'MC'},
];

Set<String> _capitalNames(Country country) => {
  ...country.capital,
  for (final names in country.capitalTranslations.values) ...names,
};

/// Whether [a] and [b] could both be right for the same flag or capital.
bool _areAmbiguous(Country a, Country b) =>
    a.cca3 == b.cca3 ||
    _lookalikeFlags.any((pair) => pair.containsAll([a.cca2, b.cca2])) ||
    _capitalNames(a).intersection(_capitalNames(b)).isNotEmpty;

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
