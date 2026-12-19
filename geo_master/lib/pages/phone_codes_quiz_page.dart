import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/services/country_names.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:geo_master/widgets/status_colors.dart';
import 'package:geo_master/widgets/world_map.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

class PhoneCodesQuizPage extends StatefulWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const PhoneCodesQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup(),
  });

  /// Each code once, even when several countries share it.
  static Set<String> askedCodes() => {
    for (final c in CountryService.memory!)
      if (c.isPlayable) c.callingCode,
  };

  @override
  State<PhoneCodesQuizPage> createState() => _PhoneCodesQuizPageState();
}

class _PhoneCodesQuizPageState extends State<PhoneCodesQuizPage> {
  late final l10n = AppStrings.of(widget.language);
  // The home page only opens the quiz once the countries are loaded.
  final List<Country> _countries = CountryService.memory!
      .where((c) => c.isPlayable)
      .toList();
  late final _names = CountryNames(_countries, widget.language);

  late final List<String> _codes =
      (PhoneCodesQuizPage.askedCodes().toList()..shuffle())
          .take(widget.setup.questionCount ?? _countries.length)
          .toList();
  int _currentIndex = 0;
  int _score = 0;
  Country? _selected;
  final _stopwatch = Stopwatch()..start();
  bool _saving = false;

  final _transform = MapTransform(WorldMap.size);
  WorldMap? _map;
  String? _svg;
  Map<Offset, bool> _marks = {};

  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  bool _typed = false;
  bool _unknownName = false;

  String get _code => _codes[_currentIndex];
  bool get _isLast => _currentIndex == _codes.length - 1;
  bool get _isRight => _selected!.answersCallingCode(_code);
  Iterable<Country> get _answers =>
      _countries.where((c) => c.callingCode == _code);

  @override
  void initState() {
    super.initState();
    _loadMap();
  }

  @override
  void dispose() {
    _transform.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadMap() async {
    final raw = await rootBundle.loadString(WorldMap.asset);
    if (!mounted) return;
    setState(() {
      _map = WorldMap(raw, _countries, Theme.of(context).colorScheme);
      _colorMap();
    });
  }

  /// Shows the result of the question on the map, once there is one.
  void _colorMap() {
    final map = _map;
    if (map == null) return;
    var svg = map.svg;
    final marks = <Offset, bool>{};
    if (_selected != null) {
      final results = {
        _selected!: _isRight,
        for (final country in _answers) country: true,
      };
      for (final MapEntry(key: country, value: right) in results.entries) {
        svg = map.colored(svg, country.cca2, right ? guessedColor : wrongColor);
        final anchor = map.anchor(country.cca2);
        if (anchor != null) marks[anchor] = right;
      }
    }
    _svg = svg;
    _marks = marks;
  }

  void _onMapTap(Offset point) {
    final scale = _transform.value.getMaxScaleOnAxis();
    final code = _map!.at(point, scale);
    if (code == null) return;
    _answer(_countries.firstWhere((c) => c.cca2 == code));
  }

  void _onNameSubmitted() {
    final name = Country.normalize(_textController.text);
    final country = _names.byName(name) ?? _names.byAlias(name);
    if (country == null) {
      setState(() => _unknownName = name.isNotEmpty);
      _focusNode.requestFocus();
      return;
    }
    _answer(country, typed: true);
  }

  void _answer(Country country, {bool typed = false}) {
    if (_selected != null) return;
    if (_isLast) _stopwatch.stop();
    setState(() {
      _selected = country;
      _typed = typed;
      if (_isRight) _score++;
      _colorMap();
    });
    // After the layout: the result can make the map smaller.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final right = [
        for (final MapEntry(key: point, value: right) in _marks.entries)
          if (right) point,
      ];
      if (mounted && right.isNotEmpty) _transform.showOneOf(right);
    });
  }

  Future<void> _next() async {
    if (_isLast) {
      // Pressed again while a slow save is running.
      if (_saving) return;
      _saving = true;
      try {
        await saveScoreWithAuthGate(
          context: context,
          quizType: 'phone_codes',
          score: _score,
          total: _codes.length,
          time: _stopwatch.elapsed,
          practice: !widget.setup.isStandard,
        );
      } finally {
        _saving = false;
      }
      return;
    }
    setState(() {
      _currentIndex++;
      _selected = null;
      _unknownName = false;
      _textController.clear();
      _colorMap();
    });
    // Only for who types: on a phone, the keyboard would hide the map.
    if (_typed) _focusNode.requestFocus();
  }

  String get _result {
    if (_selected == null) return '';
    final answers = {
      if (_isRight) _selected!,
      ..._answers,
    }.map((c) => c.nameIn(widget.language)).join(', ');
    return _isRight
        ? '${l10n.correct} $answers'
        : '${l10n.incorrect} $answers\n'
              '${l10n.yourAnswer} ${_selected!.nameIn(widget.language)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        leading: BackButton(color: colorScheme.primary),
        title: Text(
          l10n.phoneCodesTitle,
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
                '${_currentIndex + 1} / ${_codes.length}',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // Only scrolls when large text or the keyboard leaves no room.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(child: _buildQuiz(colorScheme)),
          ),
        ),
      ),
    );
  }

  Widget _buildQuiz(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _codes.length,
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
                  MapLegend(smallCountryColor, l10n.smallCountry),
                  Text(
                    '${l10n.score}: $_score',
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _code,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    l10n.phoneCodesQuestion,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Stack(
            children: [
              // The least height of the map, which has none of its own.
              const SizedBox(height: 160),
              Positioned.fill(
                left: 12,
                right: 12,
                child: _svg == null
                    ? Center(
                        child: CircularProgressIndicator(
                          color: colorScheme.primary,
                        ),
                      )
                    : ZoomableMap(
                        svg: _svg!,
                        size: WorldMap.size,
                        semanticsLabel: l10n.worldMap,
                        l10n: l10n,
                        transform: _transform,
                        onTap: _onMapTap,
                        marks: (transform) => _ResultPainter(
                          dotPositions: _map!.dots,
                          marks: _marks,
                          transform: transform,
                        ),
                      ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Always in the tree, so that screen readers announce the change.
              Semantics(
                liveRegion: true,
                child: Text(
                  _result,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _selected != null && _isRight
                        ? colorScheme.success
                        : colorScheme.error,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (_selected == null)
                TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.countryName,
                    hintText: l10n.countryExample,
                    errorText: _unknownName ? l10n.unknownCountry : null,
                    filled: true,
                    fillColor: colorScheme.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      tooltip: l10n.submitAnswer,
                      icon: const Icon(Icons.check),
                      onPressed: _onNameSubmitted,
                    ),
                  ),
                  onSubmitted: (_) => _onNameSubmitted(),
                )
              else
                ElevatedButton(
                  autofocus: true,
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _isLast ? l10n.seeResults : l10n.next,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The dots of the small countries, then a check or a cross on the answers:
/// a small country would not be seen, nor the colors by everyone.
class _ResultPainter extends SmallCountryDotPainter {
  /// Whether the country at each point is right.
  final Map<Offset, bool> marks;

  _ResultPainter({
    required super.dotPositions,
    required this.marks,
    required super.transform,
  }) : super(
         correctCodes: const {},
         finished: false,
         pulse: kAlwaysCompleteAnimation,
       );

  @override
  void paint(Canvas canvas, Size size) {
    super.paint(canvas, size);
    for (final MapEntry(key: point, value: right) in marks.entries) {
      final center = MatrixUtils.transformPoint(transform.value, point);
      if (!size.contains(center)) continue;

      final sign = Path();
      if (right) {
        sign
          ..moveTo(-5, 0)
          ..lineTo(-1.5, 4)
          ..lineTo(5, -4);
      } else {
        sign
          ..moveTo(-4, -4)
          ..lineTo(4, 4)
          ..moveTo(4, -4)
          ..lineTo(-4, 4);
      }
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..color = right ? Colors.black : Colors.white;
      canvas
        ..drawCircle(
          center,
          10,
          Paint()..color = right ? guessedColor : wrongColor,
        )
        ..drawCircle(center, 10, line..strokeWidth = 1.5)
        ..drawPath(sign.shift(center), line..strokeWidth = 2.5);
    }
  }
}
