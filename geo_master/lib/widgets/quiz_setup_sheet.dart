import 'package:flutter/material.dart';
import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/enums/game_mode.dart';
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
  late QuizSetup _choice = _setup(widget.game.modes.firstOrNull);

  /// With the standard number of questions if [count] is not given.
  QuizSetup _setup(GameMode? mode, {Continent? continent, (int?,)? count}) {
    final standardCount = widget.game.standardCountOf(mode);
    return QuizSetup(
      mode: mode,
      continent: continent,
      questionCount: count == null ? standardCount : count.$1,
      standardCount: standardCount,
    );
  }

  void _choose(QuizSetup setup) => setState(() => _choice = setup);

  String _modeName(GameMode mode) => switch (mode) {
    GameMode.choose => widget.l10n.modeChoose,
    GameMode.type => widget.l10n.modeType,
    GameMode.map => widget.l10n.modeMap,
    GameMode.random => widget.l10n.modeRandom,
    GameMode.daily => widget.l10n.modeDaily,
    GameMode.flagCards => widget.l10n.flagsTitle,
    GameMode.capitalCards => widget.l10n.capitalsTitle,
    GameMode.mapCards => widget.l10n.deckMap,
  };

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
    final total = game.total(_choice);
    final isDaily = _choice.mode == GameMode.daily;
    final List<int?> counts = isDaily
        ? const [1]
        : game.counts ??
              [...QuizSetup.questionCounts.where((n) => n < total), null];
    // South America has fewer than 20 countries: they are all asked instead.
    final count = counts.contains(_choice.questionCount)
        ? _choice.questionCount
        : counts.last;
    final mode = _choice.mode;
    final continent = _choice.continent;
    final setup = _setup(mode, continent: continent, count: (count,));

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
            if (game.modes.isNotEmpty)
              _choices(l10n.gameMode, [
                for (final other in game.modes)
                  (
                    _modeName(other),
                    other == mode,
                    () => _choose(
                      _setup(
                        other,
                        continent: other == GameMode.daily ? null : continent,
                      ),
                    ),
                  ),
              ]),
            if (game.hasContinents && !isDaily)
              _choices(l10n.continent, [
                for (final other in [
                  null,
                  // None if the server doesn't send the continents yet.
                  ...Continent.values.where(
                    (c) => game.total(_setup(mode, continent: c)) > 0,
                  ),
                ])
                  (
                    l10n.continents[other] ?? l10n.wholeWorld,
                    other == continent,
                    () => _choose(
                      _setup(
                        mode,
                        continent: other,
                        count: (_choice.questionCount,),
                      ),
                    ),
                  ),
              ]),
            _choices(l10n.questionCount, [
              for (final n in counts)
                (
                  n?.toString() ??
                      l10n.allQuestions.replaceFirst('{count}', '$total'),
                  n == count,
                  () =>
                      _choose(_setup(mode, continent: continent, count: (n,))),
                ),
            ]),
            if (game.hasScore)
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
