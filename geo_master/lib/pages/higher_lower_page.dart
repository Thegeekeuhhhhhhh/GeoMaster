import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/widgets/round_game.dart';
import 'package:geo_master/widgets/status_colors.dart';

/// Which of two countries has more people, or more land? Until one mistake.
class HigherLowerPage extends RoundGame {
  const HigherLowerPage({
    super.key,
    required super.language,
    required super.setup,
  });

  @override
  State<HigherLowerPage> createState() => _HigherLowerPageState();
}

class _HigherLowerPageState extends RoundGameState<HigherLowerPage> {
  /// Closer numbers depend on the year and the source.
  static const _leastRatio = 1.2;

  final _random = Random();
  late bool _aboutPeople;
  late List<Country> _pair;
  Country? _chosen;

  @override
  String get quizType => 'higher_lower';
  @override
  String get title => l10n.higherTitle;
  @override
  int get roundPoints => 1;

  num _value(Country c) => _aboutPeople ? c.population : c.area;
  Country get _answer =>
      _value(_pair.first) > _value(_pair.last) ? _pair.first : _pair.last;

  @override
  void startRound() {
    _chosen = null;
    _aboutPeople = _random.nextBool();
    do {
      _pair = ([...countries]..shuffle(_random)).take(2).toList();
    } while (_value(_answer) <
        _leastRatio * _value(_pair.firstWhere((c) => c != _answer)));
  }

  void _choose(Country country) {
    if (roundOver) return;
    setState(() {
      _chosen = country;
      final isRight = country == _answer;
      endRound(isRight ? 1 : 0, gameOver: !isRight);
    });
  }

  @override
  List<Widget> buildRound(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isRight = _chosen == _answer;
    return [
      Semantics(
        liveRegion: true,
        child: Text(
          _aboutPeople ? l10n.morePeople : l10n.moreLand,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 16),
      for (final country in _pair)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _card(country, colorScheme),
        ),
      Semantics(
        liveRegion: true,
        child: Text(
          !roundOver
              ? ''
              : isRight
              ? l10n.correct
              : '${l10n.incorrect} ${nameOf(_answer)}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isRight ? colorScheme.success : colorScheme.error,
          ),
        ),
      ),
    ];
  }

  Widget _card(Country country, ColorScheme colorScheme) {
    final isAnswer = roundOver && country == _answer;
    final isWrong = roundOver && !isAnswer && country == _chosen;
    final color = isAnswer
        ? colorScheme.success
        : isWrong
        ? colorScheme.error
        : colorScheme.onSurface;
    final value = MaterialLocalizations.of(
      context,
    ).formatDecimal(_value(country).round());

    return OutlinedButton(
      onPressed: roundOver ? null : () => _choose(country),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        disabledForegroundColor: color,
        padding: const EdgeInsets.all(20),
        side: BorderSide(
          color: isAnswer || isWrong ? color : colorScheme.outline,
          width: 2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        children: [
          CountryFlag(country, height: 72),
          const SizedBox(height: 12),
          Text(
            nameOf(country),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (roundOver) ...[
            const SizedBox(height: 4),
            Text(
              _aboutPeople ? '${l10n.population}: $value' : '$value km²',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            // Not by color alone.
            if (isAnswer) const Icon(Icons.check_circle),
            if (isWrong) const Icon(Icons.cancel),
          ],
        ],
      ),
    );
  }
}
