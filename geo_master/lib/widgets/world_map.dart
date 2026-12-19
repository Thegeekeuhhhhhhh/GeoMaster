import 'package:flutter/material.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/quiz_map.dart';
import 'package:xml/xml.dart';

/// The drawing of the world, with the countries of a quiz to color and click.
class WorldMap extends QuizMap {
  static const asset = 'assets/world_map.svg';
  static const size = Size(1009.6727, 665.96301);

  static const _stroke =
      'stroke="#000000" stroke-width="0.4" stroke-linejoin="round"';

  static const _forceSmallCountries = {
    "AD",
    "AG",
    "BB",
    "BH",
    "BN",
    "BS",
    "CV",
    "CY",
    "DM",
    "FJ",
    "FM",
    "GD",
    "KI",
    "KM",
    "KN",
    "LC",
    "LI",
    "LU",
    "MC",
    "MH",
    "MT",
    "MU",
    "MV",
    "NR",
    "PS",
    "PW",
    "SB",
    "SC",
    "SG",
    "SM",
    "ST",
    "TL",
    "TO",
    "TT",
    "TV",
    "VA",
    "VC",
    "VU",
    "WS",
  };

  static const _westBank = Offset(573.8, 368.8);

  final String _unguessedHex;

  @override
  Size get mapSize => size;

  @override
  late final String svg;

  /// [raw] is the content of [asset].
  WorldMap(String raw, List<Country> countries, ColorScheme colorScheme)
    : _unguessedHex = colorScheme.surfaceContainerHighest.svgHex {
    final codes = {for (final c in countries) c.cca2.toUpperCase()};
    for (final path in XmlDocument.parse(raw).findAllElements('path')) {
      final code = path.getAttribute('id')?.toUpperCase();
      final d = path.getAttribute('d');
      if (code == null || d == null || !codes.contains(code)) continue;

      final bounds = addShape(code, d);
      if (bounds != null && _forceSmallCountries.contains(code)) {
        dots[code] = code == 'PS'
            // The center between Gaza and the West Bank is in Israel.
            ? _westBank
            : bounds.center;
      }
    }

    var drawing = QuizMap.inlineCss(raw);
    for (final code in codes) {
      drawing = drawing.replaceFirst(
        'id="$code" fill="#D0D0D0"',
        'id="$code" fill="$_unguessedHex" $_stroke',
      );
      drawing = drawing.replaceFirst(
        'id="$code" />',
        'id="$code" fill="$_unguessedHex" $_stroke />',
      );
    }
    // What is left is out of play: a faint outline, like the sea inside.
    svg = drawing.replaceAllMapped(
      RegExp(r'(id="\w+") />'),
      (path) =>
          '${path[1]} fill="${colorScheme.surface.svgHex}" '
          'stroke="${colorScheme.outlineVariant.svgHex}" stroke-width="0.4" />',
    );
  }

  @override
  String colored(String drawing, String cca2, Color color) {
    final code = cca2.toUpperCase();
    return drawing.replaceFirst(
      'id="$code" fill="$_unguessedHex" $_stroke',
      'id="$code" fill="${color.svgHex}" $_stroke',
    );
  }
}
