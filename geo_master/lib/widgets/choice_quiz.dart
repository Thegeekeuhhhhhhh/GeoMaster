import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:geo_master/widgets/quiz_results.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/typed_answer.dart';

class QuizQuestion {
  /// What the question is about: a flag, a name, ...
  final Widget prompt;
  final List<String> labels;
  final int correctIndex;

  /// Every way to type the answer, as written by [Country.normalize].
  final Set<String> accepted;

  const QuizQuestion({
    required this.prompt,
    required this.labels,
    required this.correctIndex,
    this.accepted = const {},
  });
}

/// The name of a place, as the [QuizQuestion.prompt].
class NamePrompt extends StatelessWidget {
  final String name;

  const NamePrompt(this.name, {super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      name,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

/// How to ask the player to type the answers of a [ChoiceQuiz].
class TypedAnswers {
  /// The name of the text field.
  final String label;

  /// See [TypedAnswer.known].
  final Set<String> known;
  final String unknownMessage;

  const TypedAnswers({
    required this.label,
    required this.known,
    required this.unknownMessage,
  });
}

/// A quiz with one prompt at a time: asks the [questions] in random order, up to the
/// number in the [setup], then shows the mistakes.
class ChoiceQuiz extends StatefulWidget {
  final String quizType;
  final String title;

  /// The text shown under every prompt.
  final String instruction;

  /// Read again for each new game, to draw new choices.
  final Iterable<QuizQuestion> questions;
  final QuizSetup setup;

  /// If null, the player chooses between the labels of the question.
  final TypedAnswers? typed;
  final AppStrings l10n;

  const ChoiceQuiz({
    super.key,
    required this.quizType,
    required this.title,
    required this.instruction,
    required this.questions,
    this.setup = const QuizSetup(),
    this.typed,
    required this.l10n,
  });

  @override
  State<ChoiceQuiz> createState() => _ChoiceQuizState();
}

class _ChoiceQuizState extends State<ChoiceQuiz> {
  late List<QuizQuestion> _questions;
  late bool _practice;
  late int _currentIndex;
  late int _score;
  late List<Mistake> _mistakes;
  late int? _selectedIndex;

  /// What the player answered, null before that.
  late String? _answer;
  late bool _finished;
  late Stopwatch _stopwatch;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() => _start(
    widget.questions,
    count: widget.setup.questionCount,
    practice: !widget.setup.isStandard,
  );

  /// Asks [count] of the [questions], or all of them if null.
  void _start(
    Iterable<QuizQuestion> questions, {
    int? count,
    required bool practice,
  }) {
    final all = questions.toList()..shuffle();
    _questions = all.take(count ?? all.length).toList();
    _practice = practice;
    _currentIndex = 0;
    _score = 0;
    _mistakes = [];
    _selectedIndex = _answer = null;
    _finished = false;
    _stopwatch = Stopwatch()..start();
  }

  QuizQuestion get _current => _questions[_currentIndex];
  bool get _isLast => _currentIndex == _questions.length - 1;

  void _selectAnswer(int index) => _submit(
    _current.labels[index],
    isRight: index == _current.correctIndex,
    index: index,
  );

  void _submit(String answer, {required bool isRight, int? index}) {
    if (_answer != null) return;
    if (_isLast) _stopwatch.stop();
    setState(() {
      _selectedIndex = index;
      _answer = answer;
      if (isRight) {
        _score++;
      } else {
        _mistakes.add((_current, answer));
      }
    });
  }

  Future<void> _next() async {
    if (!_isLast) {
      setState(() {
        _currentIndex++;
        _selectedIndex = _answer = null;
      });
    } else if (_practice) {
      _showResults();
    } else {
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
          onDone: (_) => _showResults(),
        );
      } finally {
        _saving = false;
      }
    }
  }

  void _showResults() => setState(() => _finished = true);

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
          widget.l10n.continents[widget.setup.continent] ?? widget.title,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (!_finished)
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
      body: _finished
          ? QuizResults(
              score: _score,
              total: _questions.length,
              time: _stopwatch.elapsed,
              mistakes: _mistakes,
              practice: _practice,
              onPlayAgain: () => setState(_startGame),
              onPracticeMistakes: () => setState(
                () => _start([
                  for (final (question, _) in _mistakes) question,
                ], practice: true),
              ),
              l10n: widget.l10n,
            )
          : _buildQuiz(colorScheme),
    );
  }

  Widget _buildQuiz(ColorScheme colorScheme) {
    final progress = (_currentIndex + 1) / _questions.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            children: [
              QuizTimer(stopwatch: _stopwatch, l10n: widget.l10n),
              Text(
                '${widget.l10n.score}: $_score',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Container(
            // Grows with long names in a large text size.
            constraints: const BoxConstraints(minHeight: 180),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: _current.prompt,
          ),
          const SizedBox(height: 24),

          Text(
            widget.instruction,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),

          if (widget.typed case final typed?) ...[
            if (_answer == null)
              TypedAnswer(
                key: ValueKey(_currentIndex),
                label: typed.label,
                known: typed.known,
                unknownMessage: typed.unknownMessage,
                onSubmitted: (text) => _submit(
                  text,
                  isRight: _current.accepted.contains(Country.normalize(text)),
                ),
                onSkipped: () => _submit(widget.l10n.dontKnow, isRight: false),
                l10n: widget.l10n,
              ),
            // Always in the tree, so that screen readers announce the change.
            AnswerResult(
              isRight: _answer == null
                  ? null
                  : _mistakes.lastOrNull?.$1 != _current,
              answer: _current.labels[_current.correctIndex],
              l10n: widget.l10n,
            ),
          ] else
            AnswerChoices(
              labels: _current.labels,
              correctIndex: _current.correctIndex,
              selectedIndex: _selectedIndex,
              onSelected: _selectAnswer,
              l10n: widget.l10n,
            ),
          const SizedBox(height: 16),

          if (_answer != null)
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
                _isLast ? widget.l10n.seeResults : widget.l10n.next,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
