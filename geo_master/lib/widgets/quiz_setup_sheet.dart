import 'package:flutter/material.dart';
import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/game.dart';
import 'package:geo_master/models/quiz_setup.dart';

/// Lets the player choose a game, and closes with its [QuizSetup].
class QuizSetupSheet extends StatefulWidget {
  final Game game;
  final AppStrings l10n;

  const QuizSetupSheet({super.key, required this.game, required this.l10n});

  @override
  State<QuizSetupSheet> createState() => _QuizSetupSheetState();
}

class _QuizSetupSheetState extends State<QuizSetupSheet> {
  late QuizSetup _choice = _setup(null, widget.game.standardCount);

  QuizSetup _setup(Continent? continent, int? questionCount) => QuizSetup(
    continent: continent,
    questionCount: questionCount,
    standardCount: widget.game.standardCount,
  );

  void _choose(Continent? continent, int? questionCount) =>
      setState(() => _choice = _setup(continent, questionCount));

  Widget _choices(String label, List<(String, bool, VoidCallback)> choices) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final (text, selected, onSelected) in choices)
                ChoiceChip(
                  label: Text(text),
                  selected: selected,
                  onSelected: (_) => onSelected(),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final game = widget.game;
    final total = game.total(_choice.continent);
    final counts = [...QuizSetup.questionCounts.where((n) => n < total), null];
    // South America has fewer than 20 countries: they are all asked instead.
    final count = counts.contains(_choice.questionCount)
        ? _choice.questionCount
        : null;
    final setup = _setup(_choice.continent, count);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                game.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(game.description),
            const SizedBox(height: 16),
            if (game.hasContinents)
              _choices(l10n.continent, [
                for (final continent in [
                  null,
                  // None if the server doesn't send the continents yet.
                  ...Continent.values.where((c) => game.total(c) > 0),
                ])
                  (
                    l10n.continents[continent] ?? l10n.wholeWorld,
                    continent == _choice.continent,
                    () => _choose(continent, _choice.questionCount),
                  ),
              ]),
            _choices(l10n.questionCount, [
              for (final n in counts)
                (
                  n?.toString() ??
                      l10n.allQuestions.replaceFirst('{count}', '$total'),
                  n == count,
                  () => _choose(_choice.continent, n),
                ),
            ]),
            Semantics(
              liveRegion: true,
              child: Text(
                setup.isStandard ? l10n.standardGame : l10n.practiceGame,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, setup),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(l10n.play),
            ),
          ],
        ),
      ),
    );
  }
}
