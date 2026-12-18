import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';

class CountriesMapPageState extends State<CountriesMapPage>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  List<Country> _countries = [];

  final Set<String> _correctCodes = {};

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  String? _cachedSvg;

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _quizFinished = false;
  bool _resultsShown = false;

  late final l10n = AppStrings.of(widget.language);

  final Map<String, Country> _byTrimmedName = {};
  final Map<String, Country> _byShortName = {};
  final Map<String, Country> _byAlias = {};

  void _buildLookups() {
    for (final c in _countries) {
      _byTrimmedName[c.trimmedName] = c;
      _byTrimmedName[Country.normalize(c.nameIn(widget.language))] = c;
      for (final alias in c.aliases) {
        _byAlias[Country.normalize(alias)] = c;
      }
      if (c.shortName.isNotEmpty) {
        _byShortName[c.shortName] = c;
      }
    }

    for (final entry in CountryService.countryNames.entries) {
      final normalizedAlias = entry.key;
      final country = entry.value;

      if (_countries.any((c) => c.cca2 == country.cca2)) {
        _byTrimmedName.putIfAbsent(normalizedAlias, () => country);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final temp = CountryService.memory ?? [];
    _countries = temp.where(widget.setup.includes).toList();
    _buildLookups();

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

  Map<String, Offset> _smallCountryDots = {};

  Future<void> _loadSvg() async {
    var raw = await rootBundle.loadString('assets/world_map.svg');
    if (!mounted) return;
    raw = _inlineCssToAttributes(raw);

    final bounds = _parseCountryBounds(raw);
    final dots = _computeSmallCountryDots(bounds);

    final initialSvg = _buildSvgFromScratch(raw);

    setState(() {
      _cachedSvg = initialSvg;
      _smallCountryDots = dots;
    });
  }

  Map<String, Rect> _parseCountryBounds(String svgRaw) {
    final doc = XmlDocument.parse(svgRaw);
    final Map<String, Rect> bounds = {};

    for (final path in doc.findAllElements('path')) {
      final id = path.getAttribute('id');
      final d = path.getAttribute('d');
      if (id == null || d == null) continue;

      try {
        final rect = parseSvgPathData(d).getBounds();
        if (rect.isEmpty) continue;
        final key = id.toUpperCase();
        bounds[key] = bounds.containsKey(key)
            ? bounds[key]!.expandToInclude(rect)
            : rect;
      } catch (_) {}
    }

    return bounds;
  }

  static const Set<String> _forceSmallCountries = {
    "AD",
    "AG",
    "BB",
    "BH",
    "BN",
    "BS",
    "CV",
    "CY",
    "DM",
    "FJ",
    "FM",
    "GD",
    "KI",
    "KM",
    "KN",
    "LC",
    "LI",
    "LU",
    "MC",
    "MH",
    "MT",
    "MU",
    "MV",
    "NR",
    "PS",
    "PW",
    "SB",
    "SC",
    "SG",
    "SM",
    "ST",
    "TL",
    "TO",
    "TT",
    "TV",
    "VA",
    "VC",
    "VU",
    "WS",
  };

  Map<String, Offset> _computeSmallCountryDots(Map<String, Rect> bounds) {
    final validCodes = _countries.map((c) => c.cca2.toUpperCase()).toSet();
    final Map<String, Offset> dots = {};
    for (final entry in bounds.entries) {
      if (!validCodes.contains(entry.key)) continue;
      if (_forceSmallCountries.contains(entry.key)) {
        dots[entry.key] = entry.value.center;
      }
    }
    return dots;
  }

  String _inlineCssToAttributes(String svg) {
    svg = svg.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');
    final styleRegex = RegExp(
      r'\.([\w]+)\s*\{[^}]*fill\s*:\s*(#[0-9a-fA-F]+)[^}]*\}',
    );

    final Map<String, String> classFills = {};
    for (final match in styleRegex.allMatches(svg)) {
      classFills[match.group(1)!] = match.group(2)!;
    }

    final defaultFill = classFills['state'] ?? '#D0D0D0';
    svg = svg.replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true), '');

    svg = svg.replaceAllMapped(RegExp(r'<path class="([\w\s]+)"'), (match) {
      final classes = match.group(1)!.trim().split(RegExp(r'\s+'));
      String fill = defaultFill;
      for (final cls in classes) {
        if (classFills.containsKey(cls) && cls != 'state') {
          fill = classFills[cls]!;
          break;
        }
      }
      return '<path fill="$fill" class="${classes.join(' ')}"';
    });

    return svg;
  }

  String get _unguessedCountryHex {
    return _colorScheme.surfaceContainerHighest.svgHex;
  }

  // Builds the full SVG string from scratch, only called once
  String _buildSvgFromScratch(String base) {
    var svg = base;
    final unguessedHex = _unguessedCountryHex;
    const stroke =
        'stroke="#000000" stroke-width="0.4" stroke-linejoin="round"';

    for (final state in _countries) {
      final code = state.cca2.toUpperCase();
      final fill = _correctCodes.contains(state.cca2.toLowerCase())
          ? guessedColor.svgHex
          : _quizFinished
          ? missedColor.svgHex
          : unguessedHex;

      svg = svg.replaceFirst(
        'id="$code" fill="#D0D0D0"',
        'id="$code" fill="$fill" $stroke',
      );
      svg = svg.replaceFirst(
        'id="$code" />',
        'id="$code" fill="$fill" $stroke />',
      );
    }

    // What is left is out of play: a faint outline, like the sea inside.
    return svg.replaceAllMapped(
      RegExp(r'(id="\w+") />'),
      (path) =>
          '${path[1]} fill="${_colorScheme.surface.svgHex}" '
          'stroke="${_colorScheme.outlineVariant.svgHex}" stroke-width="0.4" />',
    );
  }

  void _patchCachedSvg(String cca2, Color color) {
    if (_cachedSvg == null) return;
    final code = cca2.toUpperCase();
    const stroke =
        'stroke="#000000" stroke-width="0.4" stroke-linejoin="round"';
    final fill = color.svgHex;
    final unguessedHex = _unguessedCountryHex;

    var svg = _cachedSvg!;
    svg = svg.replaceFirst(
      'id="$code" fill="$unguessedHex" $stroke',
      'id="$code" fill="$fill" $stroke',
    );
    svg = svg.replaceFirst(
      'id="$code" fill="$unguessedHex" $stroke />',
      'id="$code" fill="$fill" $stroke />',
    );
    _cachedSvg = svg;
  }

  /// "uk" also starts "ukraine": such an alias only counts once submitted.
  bool _startsAnotherCountry(String input, Country match) =>
      _byTrimmedName.entries.any(
        (e) =>
            e.key.startsWith(input) &&
            e.value.cca2 != match.cca2 &&
            !_correctCodes.contains(e.value.cca2.toLowerCase()),
      );

  Future<void> _onTextChanged(String value, {bool submitted = false}) async {
    if (_quizFinished) return;

    final normalized = Country.normalize(value);

    Country? match = _byTrimmedName[normalized] ?? _byShortName[normalized];
    if (match == null) {
      match = _byAlias[normalized];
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

    if (_correctCodes.length == _countries.length) {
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
      total: _countries.length,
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
    final progress =
        _correctCodes.length / (_countries.isEmpty ? 1 : _countries.length);
    const svgViewBoxSize = Size(1009.6727, 665.96301);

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
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      MapLegend(guessedColor, l10n.guessed),
                      if (!_quizFinished)
                        MapLegend(smallCountryColor, l10n.smallCountry),
                      if (_quizFinished && _score < _countries.length)
                        MapLegend(missedColor, l10n.missed),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          '${l10n.score}: $_score / ${_countries.length}',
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
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final scaleX =
                              constraints.maxWidth / svgViewBoxSize.width;
                          final scaleY =
                              constraints.maxHeight / svgViewBoxSize.height;
                          final scale = scaleX < scaleY ? scaleX : scaleY;

                          final renderedW = svgViewBoxSize.width * scale;
                          final renderedH = svgViewBoxSize.height * scale;
                          final offsetX =
                              (constraints.maxWidth - renderedW) / 2;
                          final offsetY =
                              (constraints.maxHeight - renderedH) / 2;

                          return Stack(
                            children: [
                              Positioned(
                                left: offsetX,
                                top: offsetY,
                                width: renderedW,
                                height: renderedH,
                                child: SvgPicture.string(
                                  _cachedSvg!,
                                  semanticsLabel: l10n.worldMap,
                                  fit: BoxFit.fill,
                                  alignment: Alignment.topLeft,
                                ),
                              ),
                              AnimatedBuilder(
                                animation: _pulseAnim,
                                builder: (_, __) => CustomPaint(
                                  size: Size(
                                    constraints.maxWidth,
                                    constraints.maxHeight,
                                  ),
                                  painter: SmallCountryDotPainter(
                                    dotPositions: _smallCountryDots,
                                    correctCodes: _correctCodes,
                                    finished: _quizFinished,
                                    pulseValue: _pulseAnim.value,
                                    svgOffset: Offset(offsetX, offsetY),
                                    svgScale: scale,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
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
