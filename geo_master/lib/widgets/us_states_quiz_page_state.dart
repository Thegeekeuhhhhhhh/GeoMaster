import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

class USStatesQuizPageState extends State<USStatesQuizPage> {
  int _score = 0;
  List<USState> _usStates = [];

  final Set<String> _correctCodes = {};

  String? _svgRaw;

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final _stopwatch = Stopwatch()..start();
  bool _quizFinished = false;
  bool _resultsShown = false;

  /// How many names end the game.
  late final _target = widget.setup.countOf(_usStates.length);
  bool get _gaveUp => _quizFinished && _score < _target;

  late final l10n = AppStrings.of(widget.language);

  late ColorScheme _colorScheme;

  @override
  void initState() {
    super.initState();
    _usStates = USStatesService.memory ?? [];

    _loadSvg();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSvg() async {
    var raw = await rootBundle.loadString('assets/us_map.svg');
    if (!mounted) return;
    raw = _inlineCssToAttributes(raw);
    setState(() => _svgRaw = raw);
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

  String get _unguessedStateHex {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? '#4A5568' : '#CBD5E0';
  }

  Future<void> _onTextChanged(String value) async {
    if (_quizFinished) return;

    final normalized = USState.normalize(value);

    final match = _usStates.firstWhere(
      (s) =>
          s.trimmedName == normalized &&
          !_correctCodes.contains(s.id.toLowerCase()),
      orElse: () => USState(
        id: '',
        name: '',
        capital: '',
        population: 0,
        trimmedName: '',
      ),
    );

    if (match.id.isNotEmpty) {
      setState(() {
        _score++;
        _correctCodes.add(match.id.toLowerCase());
        _textController.clear();
      });

      if (_correctCodes.length == _target) {
        _stopwatch.stop();
        _quizFinished = true;
        await _showResults();
      }
    }
  }

  String _buildMapSvg() {
    if (_svgRaw == null) return '';
    var svg = _svgRaw!;

    final unguessedHex = _unguessedStateHex;

    for (final state in _usStates) {
      final code = state.id.toLowerCase();
      final isCorrect = _correctCodes.contains(code);

      final fill = isCorrect
          ? guessedColor.svgHex
          : _gaveUp
          ? missedColor.svgHex
          : unguessedHex;

      svg = svg.replaceFirst(
        'fill="#D0D0D0" class="$code"',
        'fill="$fill" class="$code"',
      );
      // Washington D.C. is too small to see: an outlined circle marks it.
      if (code == 'dc') {
        svg = svg.replaceFirst(
          '<circle class="state borders dccircle dc"',
          '<circle class="state borders dccircle dc" fill="$fill" '
              'stroke="#FFFFFF" stroke-width="1.5"',
        );
      }
    }

    return svg;
  }

  Future<void> _showResults() {
    setState(() => _resultsShown = true);
    return saveScoreWithAuthGate(
      context: context,
      quizType: 'states',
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

    final missedStates = _usStates
        .where((country) => !_correctCodes.contains(country.id.toLowerCase()))
        .toList();

    missedStates.sort((a, b) => a.id.compareTo(b.id));

    setState(() => _quizFinished = true);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.statesMissed),
        content: SizedBox(
          width: double.maxFinite,
          child: missedStates.isEmpty
              ? Text(l10n.guessedAll)
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: missedStates.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      dense: true,
                      title: Text(missedStates[index].name),
                    );
                  },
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
    _colorScheme = Theme.of(context).colorScheme;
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
            l10n.usTitle,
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
              child: _svgRaw == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: ZoomableMap(
                        svg: _buildMapSvg(),
                        size: const Size(959, 593),
                        semanticsLabel: l10n.usMap,
                        l10n: l10n,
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
                          l10n.stateHint,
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
                      labelText: l10n.stateName,
                      hintText: l10n.stateExample,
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
