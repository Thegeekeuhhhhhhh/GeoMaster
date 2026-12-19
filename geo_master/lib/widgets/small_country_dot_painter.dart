import 'package:flutter/material.dart';
import 'package:geo_master/widgets/map_quiz.dart';

class SmallCountryDotPainter extends CustomPainter {
  final Map<String, Offset> dotPositions;
  final Set<String> correctCodes;
  final bool finished;
  final double pulseValue;
  final Offset svgOffset;
  final double svgScale;

  const SmallCountryDotPainter({
    required this.dotPositions,
    required this.correctCodes,
    required this.finished,
    required this.pulseValue,
    required this.svgOffset,
    required this.svgScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final entry in dotPositions.entries) {
      final code = entry.key;
      final svgPos = entry.value;
      final isCorrect = correctCodes.contains(code.toLowerCase());

      final screenPos = Offset(
        svgPos.dx * svgScale + svgOffset.dx,
        svgPos.dy * svgScale + svgOffset.dy,
      );

      if (!isCorrect && !finished) {
        canvas.drawCircle(
          screenPos,
          8 * pulseValue,
          Paint()
            ..color = smallCountryColor.withOpacity(pulseValue * 0.4)
            ..style = PaintingStyle.fill,
        );
      }

      canvas.drawCircle(
        screenPos,
        5,
        Paint()
          ..color = isCorrect
              ? guessedColor
              : finished
              ? missedColor
              : smallCountryColor
          ..style = PaintingStyle.fill,
      );

      canvas.drawCircle(
        screenPos,
        5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  // The page updates correctCodes in place: comparing it finds no difference.
  @override
  bool shouldRepaint(SmallCountryDotPainter old) => true;
}
