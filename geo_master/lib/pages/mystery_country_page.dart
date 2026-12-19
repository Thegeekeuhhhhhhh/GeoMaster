import 'package:flutter/material.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/country_facts.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/flashcards.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/country_field.dart';
import 'package:geo_master/widgets/round_game.dart';
import 'package:geo_master/widgets/status_colors.dart';

/// Guess a country from clues that appear one by one.
class MysteryCountryPage extends RoundGame {
  const MysteryCountryPage({
    super.key,
    required super.language,
    required super.setup,
  });

  /// The same for everyone, and each country once before any comes back.
  static Country countryOfTheDay(List<Country> countries, DateTime date) {
    final sorted = [...countries]..sort((a, b) => a.cca3.compareTo(b.cca3));
    // 73 has no common factor with the 195 countries.
    return sorted[Flashcards.dayOf(date) * 73 % sorted.length];
  }

  @override
  State<MysteryCountryPage> createState() => _MysteryCountryPageState();
}

class _MysteryCountryPageState extends RoundGameState<MysteryCountryPage> {
  static const _clueCount = 7;

  late final _secrets = widget.setup.mode == GameMode.daily
      ? [MysteryCountryPage.countryOfTheDay(countries, DateTime.now())]
      : ([...countries]..shuffle()).take(rounds).toList();
  final _world = CountryService.memory!.where((c) => c.isPlayable);
  late final _facts = CountryFacts.load(widget.language);
  late int _shown;
  Country? _lastGuess;

  @override
  String get quizType => 'mystery';
  @override
  String get title => l10n.mysteryTitle;
  @override
  int get roundPoints => _clueCount;

  Country get _secret => _secrets[round];

  @override
  void startRound() {
    _shown = 1;
    _lastGuess = null;
  }

  void _guess(Country country) => setState(() {
    _lastGuess = country;
    if (country == _secret) {
      endRound(_clueCount - _shown + 1);
    } else if (_shown == _clueCount) {
      endRound(0);
    } else {
      _shown++;
    }
  });

  List<(String, Widget)> _clues(BuildContext context, CountryFacts facts) {
    final number = MaterialLocalizations.of(context).formatDecimal;
    String list(Iterable<String> names) =>
        names.isEmpty ? l10n.noNeighbours : names.join(', ');
    return [
      (l10n.continent, Text(l10n.continents[_secret.continent] ?? '?')),
      (
        '${l10n.population}, ${l10n.area}',
        Text(
          '${number(_secret.population)}, ${number(_secret.area.round())} km²',
        ),
      ),
      (l10n.languages, Text(list(facts.languagesOf(_secret)))),
      (l10n.currency, Text(list(facts.currenciesOf(_secret)))),
      (
        l10n.neighbours,
        Text(list(_world.where((c) => areNeighbours(c, _secret)).map(nameOf))),
      ),
      (l10n.capital, Text(_secret.capitalIn(widget.language).join(', '))),
      (
        l10n.flag,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CountryFlag(_secret, height: 72, label: l10n.flag),
        ),
      ),
    ];
  }

  @override
  List<Widget> buildRound(BuildContext context) => [
    FutureBuilder(
      future: _facts,
      builder: (context, snapshot) => snapshot.hasData
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _buildClues(context, _clues(context, snapshot.data!)),
            )
          : const Center(child: CircularProgressIndicator()),
    ),
  ];

  List<Widget> _buildClues(BuildContext context, List<(String, Widget)> clues) {
    final colorScheme = Theme.of(context).colorScheme;
    final isRight = _lastGuess == _secret;
    return [
      for (final (i, (label, clue)) in clues.indexed)
        if (i < _shown || roundOver)
          MergeSemantics(
            child: Semantics(
              liveRegion: i == _shown - 1,
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      DefaultTextStyle.merge(
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        child: clue,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      const SizedBox(height: 8),
      if (!roundOver) ...[
        CountryField(
          countries: countries,
          language: widget.language,
          onSubmitted: _guess,
          error: _lastGuess == null
              ? null
              : l10n.notThisOne.replaceFirst('{name}', nameOf(_lastGuess!)),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() {
            _lastGuess = null;
            if (_shown == _clueCount) {
              endRound(0);
            } else {
              _shown++;
            }
          }),
          child: Text(_shown == _clueCount ? l10n.dontKnow : l10n.nextClue),
        ),
      ] else
        Semantics(
          liveRegion: true,
          child: Text(
            isRight
                ? '${l10n.correct} ${nameOf(_secret)} (+${_clueCount - _shown + 1})'
                : '${l10n.incorrect} ${nameOf(_secret)}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isRight ? colorScheme.success : colorScheme.error,
            ),
          ),
        ),
    ];
  }
}
