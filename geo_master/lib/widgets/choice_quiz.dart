import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/auth_gate.dart';

class QuizQuestion {
  /// What the question is about: a flag, a name, ...
  final Widget prompt;
  final List<String> labels;
  final int correctIndex;

  const QuizQuestion({
    required this.prompt,
    required this.labels,
    required this.correctIndex,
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

/// A multiple-choice quiz: asks the [questions] in random order, up to the
/// number in the [setup].
class ChoiceQuiz extends StatefulWidget {
  final String quizType;
  final String title;

  /// The text shown under every prompt.
  final String instruction;

  /// Read once, when the quiz opens.
  final Iterable<QuizQuestion> questions;
  final QuizSetup setup;
  final AppStrings l10n;

  const ChoiceQuiz({
    super.key,
    required this.quizType,
    required this.title,
    required this.instruction,
    required this.questions,
    this.setup = const QuizSetup(),
    required this.l10n,
  });

  @override
  State<ChoiceQuiz> createState() => _ChoiceQuizState();
}

class _ChoiceQuizState extends State<ChoiceQuiz> {
  late final List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    final all = widget.questions.toList()..shuffle();
    _questions = all.take(widget.setup.questionCount ?? all.length).toList();
  }

  QuizQuestion get _current => _questions[_currentIndex];
  bool get _isLast => _currentIndex == _questions.length - 1;

  void _selectAnswer(int index) {
    if (_selectedAnswer != null) {
      return;
    }
    setState(() {
      _selectedAnswer = index;
      if (index == _current.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _next() async {
    if (!_isLast) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
      });
    } else {
      await saveScoreWithAuthGate(
        context: context,
        quizType: widget.quizType,
        score: _score,
        total: _questions.length,
        practice: !widget.setup.isStandard,
      );
    }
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
          widget.l10n.continents[widget.setup.continent] ?? widget.title,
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
      body: _buildQuiz(colorScheme),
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
          const SizedBox(height: 8),
          Text(
            '${widget.l10n.score}: $_score',
            textAlign: TextAlign.right,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 24),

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

          AnswerChoices(
            labels: _current.labels,
            correctIndex: _current.correctIndex,
            selectedIndex: _selectedAnswer,
            onSelected: _selectAnswer,
            l10n: widget.l10n,
          ),
          const SizedBox(height: 16),

          if (_selectedAnswer != null)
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
