import 'package:flutter/material.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/country_facts.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/country_field.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/round_game.dart';
import 'package:geo_master/widgets/status_colors.dart';

enum Match { exact, partial, none, higher, lower }

/// Guess a country in 7 tries: each one tells what it has in common with it.
class CountryTriesPage extends RoundGame {
  const CountryTriesPage({
    super.key,
    required super.language,
    required super.setup,
  });

  static Match compareSets(List<String> guess, List<String> secret) {
    final (a, b) = (guess.toSet(), secret.toSet());
    final common = a.intersection(b);
    return common.isEmpty
        ? Match.none
        : common.length == a.length && common.length == b.length
        ? Match.exact
        : Match.partial;
  }

  static Match compareNumbers(num guess, num secret) => guess == secret
      ? Match.exact
      : guess < secret
      ? Match.higher
      : Match.lower;

  @override
  State<CountryTriesPage> createState() => _CountryTriesPageState();
}

class _CountryTriesPageState extends RoundGameState<CountryTriesPage> {
  static const _maxTries = 7;

  late final _secrets = ([...countries]..shuffle()).take(rounds).toList();
  late final _facts = CountryFacts.load(widget.language);
  late List<Country> _tries;
  bool _repeated = false;

  @override
  String get quizType => 'tries';
  @override
  String get title => l10n.triesTitle;
  @override
  int get roundPoints => _maxTries;

  Country get _secret => _secrets[round];

  @override
  void startRound() => _tries = [];

  void _guess(Country country) => setState(() {
    _repeated = _tries.contains(country);
    if (_repeated) return;
    _tries.add(country);
    if (country == _secret) {
      endRound(_maxTries - _tries.length + 1);
    } else if (_tries.length == _maxTries) {
      endRound(0);
    }
  });

  @override
  List<Widget> buildRound(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isRight = _tries.lastOrNull == _secret;
    return [
      Semantics(
        liveRegion: true,
        child: Text(
          !roundOver
              ? l10n.triesLeft.replaceFirst(
                  '{n}',
                  '${_maxTries - _tries.length}',
                )
              : isRight
              ? '${l10n.correct} ${nameOf(_secret)}'
                    ' (+${_maxTries - _tries.length + 1})'
              : '${l10n.incorrect} ${nameOf(_secret)}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: !roundOver
                ? colorScheme.onSurface
                : isRight
                ? colorScheme.success
                : colorScheme.error,
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (roundOver)
        CountryFlag(_secret, height: 96)
      else
        CountryField(
          countries: countries,
          language: widget.language,
          onSubmitted: _guess,
          error: _repeated ? l10n.alreadyTried : null,
        ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          for (final (icon, meaning) in Match.values.map(_meaning))
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(icon, size: 16),
                  ),
                  TextSpan(text: ' $meaning'),
                ],
              ),
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      FutureBuilder(
        future: _facts,
        builder: (context, snapshot) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (snapshot.data case final facts?)
              for (final country in _tries.reversed)
                _tryCard(country, facts, colorScheme),
          ],
        ),
      ),
    ];
  }

  (IconData, String) _meaning(Match match) => switch (match) {
    Match.exact => (Icons.check, l10n.matchExact),
    Match.partial => (Icons.drag_handle, l10n.matchPartial),
    Match.none => (Icons.close, l10n.matchNone),
    Match.higher => (Icons.arrow_upward, l10n.matchHigher),
    Match.lower => (Icons.arrow_downward, l10n.matchLower),
  };

  Widget _tryCard(Country guess, CountryFacts facts, ColorScheme colorScheme) {
    final number = MaterialLocalizations.of(context).formatDecimal;
    final secret = _secret;
    final found = guess == secret;
    final borders = areNeighbours(guess, secret);
    String list(List<String> names) =>
        names.isEmpty ? '?' : names.take(3).join(', ');
    final direction = facts.directionFrom(guess, secret);

    return Card(
      key: ValueKey(guess.cca3),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CountryFlag(guess),
                Text(
                  nameOf(guess),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _fact(
                  l10n.continent,
                  l10n.continents[guess.continent] ?? '?',
                  guess.continent == secret.continent
                      ? Match.exact
                      : Match.none,
                ),
                _fact(
                  l10n.population,
                  number(guess.population),
                  CountryTriesPage.compareNumbers(
                    guess.population,
                    secret.population,
                  ),
                ),
                _fact(
                  l10n.area,
                  '${number(guess.area.round())} km²',
                  CountryTriesPage.compareNumbers(guess.area, secret.area),
                ),
                _fact(
                  l10n.languages,
                  list(facts.languagesOf(guess)),
                  CountryTriesPage.compareSets(
                    guess.languages,
                    secret.languages,
                  ),
                ),
                _fact(
                  l10n.currency,
                  list(facts.currenciesOf(guess)),
                  CountryTriesPage.compareSets(
                    guess.currencies,
                    secret.currencies,
                  ),
                ),
                if (!found) ...[
                  _fact(
                    l10n.sharesBorder,
                    borders ? l10n.yes : l10n.no,
                    borders ? Match.partial : Match.none,
                  ),
                  _fact(
                    l10n.distance,
                    '${number(facts.kilometersBetween(guess, secret))} km, '
                    '${l10n.directions.split(',')[direction]}',
                    Match.none,
                    direction: direction,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// With an arrow to the secret country instead of the match if it has a
  /// [direction].
  Widget _fact(String label, String value, Match match, {int? direction}) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = switch (match) {
      Match.exact => guessedColor,
      Match.partial => smallCountryColor,
      _ => colorScheme.surfaceContainerHighest,
    };
    final color = match == Match.exact || match == Match.partial
        ? Colors.black
        : colorScheme.onSurface;
    final (icon, meaning) = _meaning(match);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (direction == null)
              Icon(icon, size: 18, color: color, semanticLabel: meaning)
            else
              RotatedBox(
                quarterTurns: direction ~/ 2,
                child: Icon(
                  direction.isEven ? Icons.north : Icons.north_east,
                  size: 18,
                  color: color,
                ),
              ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 12, color: color)),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
