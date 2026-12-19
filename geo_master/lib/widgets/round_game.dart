import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/quiz_timer.dart';

/// The page of a game about countries, played in rounds.
abstract class RoundGame extends StatefulWidget {
  final AppLanguage language;
  final QuizSetup setup;

  const RoundGame({super.key, required this.language, required this.setup});
}

/// What these games share: the rounds, the score, the timer and the end.
abstract class RoundGameState<T extends RoundGame> extends State<T> {
  String get quizType;
  String get title;

  /// The most points a round can give.
  int get roundPoints;

  /// Draws a new round, from [round].
  void startRound();

  /// What is between the score and the button for the next round.
  List<Widget> buildRound(BuildContext context);

  late final l10n = AppStrings.of(widget.language);
  // The home page only opens the game once the countries are loaded.
  late final List<Country> countries = CountryService.memory!
      .where(widget.setup.includes)
      .toList();
  late final int rounds = widget.setup.questionCount!;

  int round = 0;
  int score = 0;

  /// Whether the answer of this round is shown.
  bool roundOver = false;
  bool _gameOver = false;
  bool _saving = false;
  final _stopwatch = Stopwatch()..start();

  String nameOf(Country country) => country.nameIn(widget.language);

  @override
  void initState() {
    super.initState();
    startRound();
  }

  /// Call it in setState. The game also ends if [gameOver].
  void endRound(int points, {bool gameOver = false}) {
    score += points;
    roundOver = true;
    _gameOver = gameOver || round == rounds - 1;
    if (_gameOver) _stopwatch.stop();
  }

  Future<void> _next() async {
    if (!_gameOver) {
      setState(() {
        round++;
        roundOver = false;
        startRound();
      });
      return;
    }
    // Pressed again while a slow save is running.
    if (_saving) return;
    _saving = true;
    try {
      await saveScoreWithAuthGate(
        context: context,
        quizType: quizType,
        score: score,
        total: rounds * roundPoints,
        time: _stopwatch.elapsed,
        practice: !widget.setup.isStandard,
      );
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final small = TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        leading: BackButton(color: colorScheme.primary),
        title: Text(
          title,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('${round + 1} / $rounds', style: small)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: (round + 1) / rounds,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    QuizTimer(stopwatch: _stopwatch, l10n: l10n),
                    Text('${l10n.score}: $score', style: small),
                  ],
                ),
                ...buildRound(context),
                if (roundOver) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    autofocus: true,
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: Text(_gameOver ? l10n.seeResults : l10n.next),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The flag of a country, with a [label] for screen readers if it is needed.
class CountryFlag extends StatelessWidget {
  final Country country;
  final double height;
  final String? label;

  const CountryFlag(this.country, {super.key, this.height = 24, this.label});

  @override
  Widget build(BuildContext context) => Image.network(
    country.flagLink,
    height: height,
    fit: BoxFit.contain,
    semanticLabel: label,
    excludeFromSemantics: label == null,
    errorBuilder: (_, _, _) =>
        SizedBox(height: height, child: const Icon(Icons.flag_outlined)),
  );
}
