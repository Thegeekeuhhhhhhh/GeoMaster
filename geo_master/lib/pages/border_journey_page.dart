import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/border_routes.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/country_field.dart';
import 'package:geo_master/widgets/locate_quiz.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/round_game.dart';
import 'package:geo_master/widgets/status_colors.dart';
import 'package:geo_master/widgets/world_map.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

/// Go from one country to another through their neighbours.
class BorderJourneyPage extends RoundGame {
  const BorderJourneyPage({
    super.key,
    required super.language,
    required super.setup,
  });

  /// 3 points for a shortest route, 2 for up to 2 more steps, then 1.
  static int pointsFor({required int steps, required int shortest}) =>
      steps <= shortest
      ? 3
      : steps <= shortest + 2
      ? 2
      : 1;

  @override
  State<BorderJourneyPage> createState() => _BorderJourneyPageState();
}

class _BorderJourneyPageState extends RoundGameState<BorderJourneyPage> {
  final _random = Random();
  late final _routes = BorderRoutes(countries);

  /// A shortest one, with both ends.
  late List<Country> _solution;
  late List<Country> _route;

  /// Going back and mistakes don't lower it.
  late int _steps;
  Country? _refused;
  WorldMap? _map;
  final _transform = MapTransform(WorldMap.size);

  @override
  String get quizType => 'journey';
  @override
  String get title => l10n.journeyTitle;
  @override
  int get roundPoints => 3;

  Country get _target => _solution.last;
  int get _shortest => _solution.length - 1;

  @override
  void initState() {
    super.initState();
    _loadMap();
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Future<void> _loadMap() async {
    final raw = await rootBundle.loadString(WorldMap.asset);
    if (!mounted) return;
    setState(() {
      _map = WorldMap(raw, countries, Theme.of(context).colorScheme);
    });
  }

  @override
  void startRound() {
    var solutions = <List<Country>>[];
    while (solutions.isEmpty) {
      final start = countries[_random.nextInt(countries.length)];
      solutions = [
        for (final route in _routes.from(start).values)
          if (route.length >= 4 && route.length <= 8) route,
      ];
    }
    _solution = solutions[_random.nextInt(solutions.length)];
    _route = [_solution.first];
    _steps = 0;
    _refused = null;
  }

  void _go(Country country) {
    if (roundOver || country == _route.last) return;
    setState(() {
      _steps++;
      if (!mayBeNeighbours(_route.last, country)) {
        _refused = country;
        return;
      }
      _refused = null;
      _route.add(country);
      if (country == _target) {
        endRound(
          BorderJourneyPage.pointsFor(steps: _steps, shortest: _shortest),
        );
      }
    });
  }

  String get _mapSvg {
    final map = _map!;
    var svg = map.svg;
    if (roundOver && _route.last != _target) {
      for (final country in _solution) {
        svg = map.colored(svg, country.cca2, missedColor);
      }
    }
    for (final country in _route) {
      svg = map.colored(svg, country.cca2, guessedColor);
    }
    return map.colored(svg, _target.cca2, smallCountryColor);
  }

  @override
  List<Widget> buildRound(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final arrived = _route.last == _target;
    return [
      Semantics(
        liveRegion: true,
        child: Text(
          l10n.journeyGoal
              .replaceFirst('{a}', nameOf(_solution.first))
              .replaceFirst('{b}', nameOf(_target)),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 12),
      _buildRoute(_route),
      const SizedBox(height: 4),
      Text(
        l10n.steps.replaceFirst('{n}', '$_steps'),
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      if (!roundOver) ...[
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.journeyHelp.replaceFirst('{name}', nameOf(_route.last)),
          ),
        ),
        const SizedBox(height: 8),
        CountryField(
          countries: countries,
          language: widget.language,
          onSubmitted: _go,
          error: _refused == null
              ? null
              : l10n.notNeighbours
                    .replaceFirst('{a}', nameOf(_route.last))
                    .replaceFirst('{b}', nameOf(_refused!)),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _route.length == 1
                  ? null
                  : () => setState(() {
                      _route.removeLast();
                      _refused = null;
                    }),
              icon: const Icon(Icons.undo),
              label: Text(l10n.goBack),
            ),
            TextButton(
              onPressed: () => setState(() => endRound(0)),
              child: Text(l10n.dontKnow),
            ),
          ],
        ),
      ] else ...[
        if (arrived)
          Semantics(
            liveRegion: true,
            child: Text(
              '${l10n.correct} '
              '(+${BorderJourneyPage.pointsFor(steps: _steps, shortest: _shortest)})',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.success,
              ),
            ),
          ),
        if (!arrived || _steps > _shortest) ...[
          Text(
            '${l10n.shortestRoute} ($_shortest)',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          _buildRoute(_solution),
        ],
      ],
      const SizedBox(height: 12),
      SizedBox(
        height: max(240, MediaQuery.sizeOf(context).height * 0.45),
        child: _map == null
            ? const Center(child: CircularProgressIndicator())
            : ZoomableMap(
                svg: _mapSvg,
                size: WorldMap.size,
                semanticsLabel: l10n.worldMap,
                l10n: l10n,
                transform: _transform,
                // The map can also be used to answer.
                onTap: (point) {
                  final code = _map!.at(
                    point,
                    _transform.value.getMaxScaleOnAxis(),
                  );
                  if (code == null) return;
                  _go(countries.firstWhere((c) => c.cca2 == code));
                },
                marks: (transform) => PlaceMarksPainter(
                  // It may be too small to be seen.
                  dotPositions: {
                    if (_route.last != _target)
                      _target.cca2: ?_map!.anchor(_target.cca2),
                  },
                  marks: {
                    for (final country in _route)
                      ?_map!.anchor(country.cca2): true,
                  },
                  transform: transform,
                ),
              ),
      ),
    ];
  }

  Widget _buildRoute(List<Country> route) => Wrap(
    spacing: 4,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final (i, country) in route.indexed) ...[
        if (i > 0) const Icon(Icons.arrow_forward, size: 16),
        CountryFlag(country, height: 18),
        Text(
          nameOf(country),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ],
  );
}
