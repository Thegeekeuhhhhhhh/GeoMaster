import 'package:flutter/material.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/quiz_map.dart';
import 'package:xml/xml.dart';

/// The drawing of the US states, by the id of USState.
class UsMap extends QuizMap {
  static const asset = 'assets/us_map.svg';
  static const size = Size(959, 593);

  final String _unguessedHex;

  @override
  Size get mapSize => size;

  @override
  late final String svg;

  /// [raw] is the content of [asset].
  UsMap(String raw, Brightness brightness)
    : _unguessedHex = brightness == Brightness.dark ? '#4A5568' : '#CBD5E0' {
    final document = XmlDocument.parse(raw);
    for (final path in document.findAllElements('path')) {
      final code = path.getAttribute('class') ?? '';
      // The longer classes are borders.
      if (code.length == 2) {
        addShape(code.toUpperCase(), path.getAttribute('d')!);
      }
    }
    // Washington D.C. is too small to see: an outlined circle marks it.
    final circle = document.findAllElements('circle').single;
    dots['DC'] = Offset(
      double.parse(circle.getAttribute('cx')!),
      double.parse(circle.getAttribute('cy')!),
    );
    svg = QuizMap.inlineCss(raw)
        .replaceAllMapped(
          RegExp(r'fill="#D0D0D0" (class="\w\w")'),
          (path) => 'fill="$_unguessedHex" ${path[1]}',
        )
        .replaceFirst(
          '<circle class="state borders dccircle dc"',
          '<circle fill="$_unguessedHex" class="dc" '
              'stroke="#FFFFFF" stroke-width="1.5"',
        );
  }

  // Twice for D.C.: its shape and its circle.
  @override
  String colored(String drawing, String code, Color color) =>
      drawing.replaceAll(
        'fill="$_unguessedHex" class="${code.toLowerCase()}"',
        'fill="${color.svgHex}" class="${code.toLowerCase()}"',
      );
}
