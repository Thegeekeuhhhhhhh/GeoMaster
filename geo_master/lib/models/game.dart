import 'package:flutter/material.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/models/quiz_setup.dart';

/// A card of the home page, with what the player can choose before playing.
class Game {
  /// In `assets/icons`.
  final String icon;
  final String title;
  final String description;
  final Color color;

  /// To choose from, starting with the usual one.
  final List<GameMode> modes;

  /// Whether the player can choose a continent.
  final bool hasContinents;

  /// The standard number of questions of the first mode: all of them if null.
  /// It is 20 in the other modes.
  final int? standardCount;

  /// The numbers of questions to choose from. If null: the usual ones that the
  /// [total] allows, and all of them.
  final List<int>? counts;

  /// False for what is only meant to learn.
  final bool hasScore;

  /// How many questions there are for this setup.
  final int Function(QuizSetup setup) total;
  final Widget Function(QuizSetup setup) page;

  const Game({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.modes = const [],
    this.hasContinents = false,
    this.standardCount = 20,
    this.counts,
    this.hasScore = true,
    required this.total,
    required this.page,
  });

  int? standardCountOf(GameMode? mode) =>
      mode == modes.firstOrNull ? standardCount : 20;
}
