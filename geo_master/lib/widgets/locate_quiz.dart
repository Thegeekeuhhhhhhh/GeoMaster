import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/quiz_map.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:geo_master/widgets/status_colors.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

class LocateQuestion {
  /// What is asked: a calling code, a name, ...
  final String prompt;

  /// The codes of the places to show as the answer.
  final List<String> answers;

  /// Whether a place is right, even if it is not one of the [answers].
  final bool Function(String code)? accepts;

  const LocateQuestion({
    required this.prompt,
    required this.answers,
    this.accepts,
  });
}

/// A quiz answered with a click on a map.
class LocateQuiz extends StatefulWidget {
  final String quizType;
  final String title;

  /// The text shown next to every prompt.
  final String instruction;
  final List<LocateQuestion> questions;
  final QuizSetup setup;
  final String mapAsset;

  /// Draws the map from the content of [mapAsset].
  final QuizMap Function(String raw, ThemeData theme) buildMap;
  final String mapLabel;

  /// What the dots of the map are. They are not explained if null.
  final String? dotsLabel;
  final String Function(String code) nameOf;

  /// The code of the place with this name. If null, the player can't type.
  final String? Function(String text)? findName;
  final AppStrings l10n;

  const LocateQuiz({
    super.key,
    required this.quizType,
    required this.title,
    required this.instruction,
    required this.questions,
    required this.setup,
    required this.mapAsset,
    required this.buildMap,
    required this.mapLabel,
    this.dotsLabel,
    required this.nameOf,
    this.findName,
    required this.l10n,
  });

  @override
  State<LocateQuiz> createState() => _LocateQuizState();
}

class _LocateQuizState extends State<LocateQuiz> {
  late final l10n = widget.l10n;
  late final List<LocateQuestion> _questions = ([
    ...widget.questions,
  ]..shuffle()).take(widget.setup.countOf(widget.questions.length)).toList();
  int _currentIndex = 0;
  int _score = 0;

  /// The code of the place the player chose.
  String? _selected;
  final _stopwatch = Stopwatch()..start();
  bool _saving = false;

  late final MapTransform _transform;
  QuizMap? _map;
  String? _svg;
  Map<Offset, bool> _marks = {};

  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  bool _typed = false;
  bool _unknownName = false;

  LocateQuestion get _question => _questions[_currentIndex];
  bool get _isLast => _currentIndex == _questions.length - 1;
  bool get _isRight =>
      _question.accepts?.call(_selected!) ??
      _question.answers.contains(_selected);

  @override
  void initState() {
    super.initState();
    _loadMap();
  }

  @override
  void dispose() {
    if (_map != null) _transform.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadMap() async {
    final raw = await rootBundle.loadString(widget.mapAsset);
    if (!mounted) return;
    setState(() {
      _map = widget.buildMap(raw, Theme.of(context));
      _transform = MapTransform(_map!.mapSize);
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
        for (final code in _question.answers) code: true,
      };
      for (final MapEntry(key: code, value: right) in results.entries) {
        svg = map.colored(svg, code, right ? guessedColor : wrongColor);
        final anchor = map.anchor(code);
        if (anchor != null) marks[anchor] = right;
      }
    }
    _svg = svg;
    _marks = marks;
  }

  void _onMapTap(Offset point) {
    final scale = _transform.value.getMaxScaleOnAxis();
    final code = _map!.at(point, scale);
    if (code != null) _answer(code);
  }

  void _onNameSubmitted() {
    final code = widget.findName!(_textController.text);
    if (code == null) {
      setState(() => _unknownName = _textController.text.trim().isNotEmpty);
      _focusNode.requestFocus();
      return;
    }
    _answer(code, typed: true);
  }

  void _answer(String code, {bool typed = false}) {
    if (_selected != null) return;
    if (_isLast) _stopwatch.stop();
    setState(() {
      _selected = code;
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
          quizType: widget.quizType,
          score: _score,
          total: _questions.length,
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
      ..._question.answers,
    }.map(widget.nameOf).join(', ');
    return _isRight
        ? '${l10n.correct} $answers'
        : '${l10n.incorrect} $answers\n'
              '${l10n.yourAnswer} ${widget.nameOf(_selected!)}';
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
          widget.title,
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
                '${_currentIndex + 1} / ${_questions.length}',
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
                  value: (_currentIndex + 1) / _questions.length,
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
                  if (widget.dotsLabel != null)
                    MapLegend(smallCountryColor, widget.dotsLabel!),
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
                      _question.prompt,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    widget.instruction,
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
                        size: _map!.mapSize,
                        semanticsLabel: widget.mapLabel,
                        l10n: l10n,
                        transform: _transform,
                        onTap: _onMapTap,
                        marks: (transform) => PlaceMarksPainter(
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
              if (_selected == null) ...[
                if (widget.findName != null)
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
                    // The default action makes the browser lose the next letters.
                    textInputAction: TextInputAction.unspecified,
                    onSubmitted: (_) => _onNameSubmitted(),
                  ),
              ] else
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
class PlaceMarksPainter extends SmallCountryDotPainter {
  /// Whether the country at each point is right.
  final Map<Offset, bool> marks;

  PlaceMarksPainter({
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
