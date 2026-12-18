import 'package:flutter/material.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';

/// The drawing of the world, with the countries of a quiz to color and click.
class WorldMap {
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

  /// By upper-case cca2, like [dots].
  final Map<String, Path> _shapes = {};

  /// Where to mark the countries too small to be seen.
  final Map<String, Offset> dots = {};

  /// The map with no country guessed.
  late final String svg;

  /// [raw] is the content of [asset].
  WorldMap(String raw, List<Country> countries, ColorScheme colorScheme)
    : _unguessedHex = colorScheme.surfaceContainerHighest.svgHex {
    final codes = {for (final c in countries) c.cca2.toUpperCase()};
    for (final path in XmlDocument.parse(raw).findAllElements('path')) {
      final code = path.getAttribute('id')?.toUpperCase();
      final d = path.getAttribute('d');
      if (code == null || d == null || !codes.contains(code)) continue;

      try {
        final shape = parseSvgPathData(d);
        if (shape.getBounds().isEmpty) continue;
        _shapes[code] = shape;
        if (_forceSmallCountries.contains(code)) {
          dots[code] = code == 'PS'
              // The center between Gaza and the West Bank is in Israel.
              ? _westBank
              : shape.getBounds().center;
        }
      } catch (_) {}
    }

    var drawing = _inlineCssToAttributes(raw);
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

  static String _inlineCssToAttributes(String svg) {
    svg = svg.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');
    final styleRegex = RegExp(
      r'\.([\w]+)\s*\{[^}]*fill\s*:\s*(#[0-9a-fA-F]+)[^}]*\}',
    );

    final Map<String, String> classFills = {};
    for (final match in styleRegex.allMatches(svg)) {
      classFills[match.group(1)!] = match.group(2)!;
    }

    final defaultFill = classFills['state'] ?? '#D0D0D0';
    svg = svg.replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true), '');

    svg = svg.replaceAllMapped(RegExp(r'<path class="([\w\s]+)"'), (match) {
      final classes = match.group(1)!.trim().split(RegExp(r'\s+'));
      String fill = defaultFill;
      for (final cls in classes) {
        if (classFills.containsKey(cls) && cls != 'state') {
          fill = classFills[cls]!;
          break;
        }
      }
      return '<path fill="$fill" class="${classes.join(' ')}"';
    });

    return svg;
  }

  /// [drawing], which is [svg] or a colored copy, with one more country colored.
  String colored(String drawing, String cca2, Color color) {
    final code = cca2.toUpperCase();
    return drawing.replaceFirst(
      'id="$code" fill="$_unguessedHex" $_stroke',
      'id="$code" fill="${color.svgHex}" $_stroke',
    );
  }

  /// The cca2 of the country clicked at [point] of the map, drawn at [scale].
  String? at(Offset point, double scale) {
    String? small;
    var distance = double.infinity;
    for (final MapEntry(key: code, value: dot) in dots.entries) {
      final toDot = (dot - point).distance * scale;
      if (toDot < distance) (small, distance) = (code, toDot);
    }
    // On the dot itself: it hides the country around it.
    if (distance <= 8) return small;

    double area(String code) {
      final bounds = _shapes[code]!.getBounds();
      return bounds.width * bounds.height;
    }

    final inside = [
      for (final MapEntry(key: code, value: shape) in _shapes.entries)
        if (shape.contains(point)) code,
    ];
    // The smallest: Lesotho is also inside the outline of South Africa.
    if (inside.isNotEmpty) {
      return inside.reduce((a, b) => area(a) <= area(b) ? a : b);
    }
    // In the sea, a whole finger (48 px) around the dot counts.
    return distance <= 24 ? small : null;
  }

  /// A point to mark the country: its dot, or a point well inside its shape.
  /// The center of the bounds can be in the sea, or in another country.
  Offset? anchor(String cca2) {
    final code = cca2.toUpperCase();
    final shape = _shapes[code];
    if (shape == null || dots.containsKey(code)) return dots[code];

    const rows = 12, columns = 24;
    final bounds = shape.getBounds();
    var best = bounds.center;
    var longest = 0;
    for (var row = 1; row < rows; row++) {
      final y = bounds.top + bounds.height * row / rows;
      var run = 0;
      for (var column = 1; column < columns; column++) {
        final x = bounds.left + bounds.width * column / columns;
        run = shape.contains(Offset(x, y)) ? run + 1 : 0;
        if (run > longest) {
          longest = run;
          best = Offset(x - bounds.width * (run - 1) / 2 / columns, y);
        }
      }
    }
    return best;
  }
}
