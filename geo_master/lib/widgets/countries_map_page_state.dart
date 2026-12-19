import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/services/country_names.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:geo_master/widgets/world_map.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

class CountriesMapPageState extends State<CountriesMapPage>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  List<Country> _countries = [];

  final Set<String> _correctCodes = {};

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  WorldMap? _map;
  String? _cachedSvg;

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final _stopwatch = Stopwatch()..start();
  bool _quizFinished = false;
  bool _resultsShown = false;

  /// How many names end the game.
  late final _target = widget.setup.countOf(_countries.length);
  bool get _gaveUp => _quizFinished && _score < _target;

  late final l10n = AppStrings.of(widget.language);
  late final CountryNames _names;

  @override
  void initState() {
    super.initState();
    final temp = CountryService.memory ?? [];
    _countries = temp.where(widget.setup.includes).toList();
    _names = CountryNames(_countries, widget.language);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseAnim = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadSvg();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulseController.value = 1;
    } else if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  ColorScheme get _colorScheme => Theme.of(context).colorScheme;

  Future<void> _loadSvg() async {
    final raw = await rootBundle.loadString(WorldMap.asset);
    if (!mounted) return;
    setState(() {
      final map = _map = WorldMap(raw, _countries, _colorScheme);
      _cachedSvg = map.svg;
      // The player can type before the map is ready.
      for (final country in _countries) {
        if (_correctCodes.contains(country.cca2.toLowerCase())) {
          _patchCachedSvg(country.cca2, guessedColor);
        } else if (_gaveUp) {
          _patchCachedSvg(country.cca2, missedColor);
        }
      }
    });
  }

  void _patchCachedSvg(String cca2, Color color) {
    if (_cachedSvg == null) return;
    _cachedSvg = _map!.colored(_cachedSvg!, cca2, color);
  }

  /// "uk" also starts "ukraine": such an alias only counts once submitted.
  bool _startsAnotherCountry(String input, Country match) => _names
      .startingWith(input)
      .any(
        (c) =>
            c.cca2 != match.cca2 &&
            !_correctCodes.contains(c.cca2.toLowerCase()),
      );

  Future<void> _onTextChanged(String value, {bool submitted = false}) async {
    if (_quizFinished) return;

    final normalized = Country.normalize(value);

    Country? match = _names.byName(normalized);
    if (match == null) {
      match = _names.byAlias(normalized);
      if (match != null &&
          !submitted &&
          _startsAnotherCountry(normalized, match)) {
        return;
      }
    }

    if (match == null || _correctCodes.contains(match.cca2.toLowerCase()))
      return;

    _correctCodes.add(match.cca2.toLowerCase());
    _patchCachedSvg(match.cca2, guessedColor);

    setState(() {
      _score++;
      _textController.clear();
    });

    if (_correctCodes.length == _target) {
      _stopwatch.stop();
      _quizFinished = true;
      await _showResults();
    }
  }

  Future<void> _showResults() {
    setState(() => _resultsShown = true);
    return saveScoreWithAuthGate(
      context: context,
      quizType: 'countries',
      score: _score,
      total: _target,
      time: _stopwatch.elapsed,
      practice: !widget.setup.isStandard,
    );
  }

  Future<void> _onBack() async {
    // Leaving the map after giving up must not lose the score.
    if (_quizFinished) return _showResults();
    if (await confirmLeave(context, l10n) && mounted) Navigator.pop(context);
  }

  Future<void> _giveUp() async {
    if (!await confirmGiveUp(context, l10n) || !mounted) return;
    _stopwatch.stop();

    final missedCountries =
        _countries
            .where(
              (country) => !_correctCodes.contains(country.cca2.toLowerCase()),
            )
            .toList()
          ..sort(
            (a, b) =>
                a.nameIn(widget.language).compareTo(b.nameIn(widget.language)),
          );

    setState(() {
      _quizFinished = true;
      for (final country in missedCountries) {
        _patchCachedSvg(country.cca2, missedColor);
      }
    });

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.countriesMissed),
        content: SizedBox(
          width: double.maxFinite,
          child: missedCountries.isEmpty
              ? Text(l10n.guessedAll)
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: missedCountries.length,
                  itemBuilder: (context, index) => ListTile(
                    dense: true,
                    title: Text(missedCountries[index].nameIn(widget.language)),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = _colorScheme;
    final progress = _correctCodes.length / (_target == 0 ? 1 : _target);

    return PopScope(
      canPop: _resultsShown || (_score == 0 && !_quizFinished),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: AppBar(
          backgroundColor: colorScheme.surface,
          elevation: 0,
          leading: BackButton(color: colorScheme.primary),
          title: Text(
            l10n.continents[widget.setup.continent] ?? l10n.mapGuessTitle,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                onPressed: _quizFinished ? null : _giveUp,
                child: Text(
                  l10n.giveUp,
                  style: TextStyle(
                    color: colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      QuizTimer(stopwatch: _stopwatch, l10n: l10n),
                      MapLegend(guessedColor, l10n.guessed),
                      if (!_quizFinished)
                        MapLegend(smallCountryColor, l10n.smallCountry),
                      if (_gaveUp) MapLegend(missedColor, l10n.missed),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          '${l10n.score}: $_score / $_target',
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              flex: 5,
              child: _cachedSvg == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: ZoomableMap(
                        svg: _cachedSvg!,
                        size: WorldMap.size,
                        semanticsLabel: l10n.worldMap,
                        l10n: l10n,
                        marks: (transform) => SmallCountryDotPainter(
                          dotPositions: _map!.dots,
                          correctCodes: _correctCodes,
                          finished: _gaveUp,
                          pulse: _pulseAnim,
                          transform: transform,
                        ),
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  if (_quizFinished && !_resultsShown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ElevatedButton(
                        onPressed: _showResults,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.seeResults),
                      ),
                    ),
                  if (!_quizFinished)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.countryHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    autofocus: true,
                    enabled: !_quizFinished,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.countryName,
                      hintText: l10n.countryExample,
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      suffixIcon: Icon(
                        Icons.edit,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onChanged: _onTextChanged,
                    // The default action makes the browser lose the next letters.
                    textInputAction: TextInputAction.unspecified,
                    onSubmitted: (value) {
                      _onTextChanged(value, submitted: true);
                      _focusNode.requestFocus();
                    },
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
