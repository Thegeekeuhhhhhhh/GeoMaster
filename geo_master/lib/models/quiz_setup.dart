import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/models/country.dart';

/// What the player chose to be asked about.
class QuizSetup {
  static const _standardCount = 20;
  static const questionCounts = [10, _standardCount];

  /// The whole world if null.
  final Continent? continent;

  /// Every question if null. The Countries quiz always asks them all.
  final int? questionCount;

  const QuizSetup({this.continent, this.questionCount = _standardCount});

  /// Any other game is a practice game: its score can't be compared, so it is
  /// not saved.
  bool get isStandard => continent == null && questionCount == _standardCount;

  bool includes(Country country) =>
      country.isPlayable &&
      (continent == null || country.continent == continent);
}
