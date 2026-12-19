import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geo_master/widgets/map_quiz.dart';

class SmallCountryDotPainter extends CustomPainter {
  final Map<String, Offset> dotPositions;
  final Set<String> correctCodes;
  final bool finished;
  final Animation<double> pulse;
  final ValueListenable<Matrix4> transform;

  SmallCountryDotPainter({
    required this.dotPositions,
    required this.correctCodes,
    required this.finished,
    required this.pulse,
    required this.transform,
  }) : super(repaint: Listenable.merge([pulse, transform]));

  @override
  void paint(Canvas canvas, Size size) {
    for (final entry in dotPositions.entries) {
      final code = entry.key;
      final isCorrect = correctCodes.contains(code.toLowerCase());

      final screenPos = MatrixUtils.transformPoint(
        transform.value,
        entry.value,
      );
      if (!size.contains(screenPos)) continue;

      if (!isCorrect && !finished) {
        canvas.drawCircle(
          screenPos,
          8 * pulse.value,
          Paint()
            ..color = smallCountryColor.withOpacity(pulse.value * 0.4)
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
