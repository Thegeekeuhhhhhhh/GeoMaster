import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

/// A drawing with places to color and click.
abstract class QuizMap {
  Size get mapSize;

  /// The map with no place colored.
  String get svg;

  /// By upper-case code, like [dots].
  final Map<String, Path> _shapes = {};

  /// Where to mark the places too small to be seen.
  final Map<String, Offset> dots = {};

  Rect? addShape(String code, String d) {
    try {
      final shape = parseSvgPathData(d);
      if (shape.getBounds().isEmpty) return null;
      _shapes[code] = shape;
      return shape.getBounds();
    } catch (_) {
      return null;
    }
  }

  /// [drawing], which is [svg] or a colored copy, with one more place colored.
  String colored(String drawing, String code, Color color);

  /// Moves the colors of the style sheet, which flutter_svg ignores, to the
  /// paths.
  static String inlineCss(String svg) {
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

  /// The code of the place clicked at [point] of the map, drawn at [scale].
  String? at(Offset point, double scale) {
    String? small;
    var distance = double.infinity;
    for (final MapEntry(key: code, value: dot) in dots.entries) {
      final toDot = (dot - point).distance * scale;
      if (toDot < distance) (small, distance) = (code, toDot);
    }
    // On the dot itself: it hides the place around it.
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

  /// A point to mark the place: its dot, or a point well inside its shape.
  /// The center of the bounds can be in the sea, or in another place.
  Offset? anchor(String code) {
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
