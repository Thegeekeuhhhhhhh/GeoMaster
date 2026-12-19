import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/flashcards.dart';
import 'package:geo_master/widgets/locate_quiz.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/round_game.dart';
import 'package:geo_master/widgets/world_map.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

/// Cards to turn over, to learn without a score.
class FlashcardsPage extends StatefulWidget {
  final AppLanguage language;
  final QuizSetup setup;

  const FlashcardsPage({
    super.key,
    required this.language,
    required this.setup,
  });

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  late final l10n = AppStrings.of(widget.language);
  // The home page only opens the cards once the countries are loaded.
  late final _countries = {
    for (final c in CountryService.memory!)
      if (widget.setup.includes(c)) c.cca2: c,
  };

  Flashcards? _progress;
  WorldMap? _map;

  /// Null until the progress is loaded. A missed card goes back to the end.
  List<String>? _cards;
  int _total = 0;
  final Set<String> _missed = {};
  bool _turned = false;

  GameMode get _deck => widget.setup.mode!;
  Country get _current => _countries[_cards!.first]!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = await Flashcards.load(_deck.name);
    final raw = _deck == GameMode.mapCards
        ? await rootBundle.loadString(WorldMap.asset)
        : null;
    if (!mounted) return;
    setState(() {
      if (raw != null) {
        _map = WorldMap(
          raw,
          _countries.values.toList(),
          Theme.of(context).colorScheme,
        );
      }
      _progress = progress;
      _cards = progress.pick(
        _countries.keys,
        widget.setup.countOf(_countries.length),
        today: Flashcards.dayOf(DateTime.now()),
        random: Random(),
      );
      _total = _cards!.length;
    });
  }

  void _answer(bool known) {
    final card = _cards!.first;
    _progress!.answer(
      card,
      known: known,
      today: Flashcards.dayOf(DateTime.now()),
    );
    setState(() {
      _cards!.removeAt(0);
      if (!known) {
        _missed.add(card);
        _cards!.add(card);
      }
      _turned = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cards = _cards;
    final done = cards == null ? 0 : _total - cards.length;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        leading: BackButton(color: colorScheme.primary),
        title: Text(
          l10n.cardsTitle,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$done / $_total',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
      body: cards == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: cards.isEmpty
                        ? _buildEnd()
                        : _buildCard(colorScheme, done),
                  ),
                ),
              ),
            ),
    );
  }

  List<Widget> _buildEnd() => [
    Semantics(
      liveRegion: true,
      child: Text(
        l10n.cardsDone,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
    const SizedBox(height: 16),
    Text(
      l10n.cardsFirstTry
          .replaceFirst('{n}', '${_total - _missed.length}')
          .replaceFirst('{total}', '$_total'),
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 8),
    Text(l10n.cardsLater, textAlign: TextAlign.center),
    const SizedBox(height: 24),
    FilledButton(
      autofocus: true,
      onPressed: () => Navigator.pop(context),
      style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
      child: Text(l10n.backHome),
    ),
  ];

  List<Widget> _buildCard(ColorScheme colorScheme, int done) {
    final country = _current;
    final name = country.nameIn(widget.language);
    const big = TextStyle(fontSize: 28, fontWeight: FontWeight.bold);
    final buttonSize = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
    );
    return [
      LinearProgressIndicator(
        value: done / _total,
        minHeight: 6,
        borderRadius: BorderRadius.circular(4),
      ),
      const SizedBox(height: 16),
      Container(
        key: ValueKey((country.cca2, done, _missed.length)),
        constraints: const BoxConstraints(minHeight: 280),
        padding: const EdgeInsets.all(20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            switch (_deck) {
              GameMode.capitalCards => Text(
                name,
                textAlign: TextAlign.center,
                style: big,
              ),
              GameMode.mapCards => SizedBox(
                height: 280,
                child: _buildMap(country),
              ),
              _ => CountryFlag(country, height: 160, label: l10n.flag),
            },
            // Always in the tree, so that screen readers announce the change.
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  !_turned
                      ? ''
                      : _deck == GameMode.capitalCards
                      ? country.capitalIn(widget.language).join(', ')
                      : name,
                  textAlign: TextAlign.center,
                  style: big.copyWith(color: colorScheme.primary),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (!_turned)
        FilledButton(
          autofocus: true,
          onPressed: () => setState(() => _turned = true),
          style: buttonSize,
          child: Text(l10n.showAnswer),
        )
      else
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _answer(false),
                style: buttonSize,
                child: Text(l10n.notYet, textAlign: TextAlign.center),
              ),
            ),
            Expanded(
              child: FilledButton(
                autofocus: true,
                onPressed: () => _answer(true),
                style: buttonSize,
                child: Text(l10n.knewIt, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
    ];
  }

  Widget _buildMap(Country country) => ZoomableMap(
    svg: _map!.colored(_map!.svg, country.cca2, guessedColor),
    size: WorldMap.size,
    semanticsLabel: l10n.worldMap,
    l10n: l10n,
    marks: (transform) => PlaceMarksPainter(
      // A small one: a check would hide the country.
      dotPositions: {country.cca2: ?_map!.anchor(country.cca2)},
      marks: const {},
      transform: transform,
    ),
  );
}
