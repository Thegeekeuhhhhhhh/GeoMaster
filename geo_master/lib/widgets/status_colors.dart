import 'package:flutter/material.dart';

/// Success and warning colors readable as text on the surface color.
extension StatusColors on ColorScheme {
  bool get _dark => brightness == Brightness.dark;

  Color get success => _dark ? Colors.green.shade300 : Colors.green.shade900;
  Color get warning => _dark ? Colors.amber.shade300 : const Color(0xFF8A4B00);

  Color forScore(double ratio) => ratio >= 0.8
      ? success
      : ratio >= 0.5
      ? warning
      : error;
}
