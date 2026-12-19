import 'package:flutter/material.dart';
import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/models/quiz_setup.dart';

/// A card of the home page, with what the player can choose before playing.
class Game {
  /// In `assets/icons`.
  final String icon;
  final String title;
  final String description;
  final Color color;

  /// Whether the player can choose a continent.
  final bool hasContinents;

  /// Every question if null.
  final int? standardCount;

  /// How many questions there are, in the whole world if the continent is null.
  final int Function(Continent? continent) total;
  final Widget Function(QuizSetup setup) page;

  const Game({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.hasContinents = false,
    this.standardCount = 20,
    required this.total,
    required this.page,
  });
}
