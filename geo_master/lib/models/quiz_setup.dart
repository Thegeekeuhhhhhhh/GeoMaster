import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/models/country.dart';

/// What the player chose to be asked about.
class QuizSetup {
  static const questionCounts = [10, 20, 50];

  /// The whole world if null.
  final Continent? continent;

  /// Every question if null.
  final int? questionCount;

  /// The number of questions of the games that can be compared.
  final int? standardCount;

  const QuizSetup({
    this.continent,
    this.questionCount = 20,
    this.standardCount = 20,
  });

  /// For the games that normally ask everything.
  const QuizSetup.all({this.continent, this.questionCount})
    : standardCount = null;

  /// Any other game is a practice game: its score can't be compared, so it is
  /// not saved.
  bool get isStandard => continent == null && questionCount == standardCount;

  /// How many of [total] questions to ask.
  int countOf(int total) =>
      questionCount == null || questionCount! > total ? total : questionCount!;

  bool includes(Country country) =>
      country.isPlayable &&
      (continent == null || country.continent == continent);
}
