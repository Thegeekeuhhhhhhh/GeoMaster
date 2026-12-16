import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Decorative icon from `assets/icons`, hidden from screen readers.
class GameIcon extends StatelessWidget {
  final String name;
  final double height;

  const GameIcon(this.name, {super.key, required this.height});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/$name.svg',
    height: height,
    excludeFromSemantics: true,
  );
}
