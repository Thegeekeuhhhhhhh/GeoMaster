import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/quiz_timer.dart';
import 'package:geo_master/widgets/status_colors.dart';

/// A question answered wrong, with the index of the player's answer.
typedef Mistake = (QuizQuestion, int);

/// The end of a [ChoiceQuiz]: the score, what to do next and the [mistakes].
class QuizResults extends StatelessWidget {
  final int score;
  final int total;
  final Duration time;
  final List<Mistake> mistakes;

  /// Whether the score was not saved.
  final bool practice;
  final VoidCallback onPlayAgain;
  final VoidCallback onPracticeMistakes;
  final AppStrings l10n;

  const QuizResults({
    super.key,
    required this.score,
    required this.total,
    required this.time,
    required this.mistakes,
    required this.practice,
    required this.onPlayAgain,
    required this.onPracticeMistakes,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final outlined = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 52),
      side: BorderSide(color: colorScheme.outline),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              mistakes.isEmpty ? l10n.perfectScore : l10n.doneTitle,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              '${l10n.scored} $score ${l10n.outOf} $total',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.time}: ${formatTime(time)}',
            textAlign: TextAlign.center,
          ),
          if (practice) ...[
            const SizedBox(height: 8),
            Text(l10n.practiceGame, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onPlayAgain,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              minimumSize: const Size(0, 52),
            ),
            child: Text(l10n.playAgain),
          ),
          if (mistakes.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onPracticeMistakes,
              style: outlined,
              child: Text(l10n.practiceMistakes, textAlign: TextAlign.center),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: outlined,
            child: Text(l10n.backHome, textAlign: TextAlign.center),
          ),
          if (mistakes.isNotEmpty) ...[
            const SizedBox(height: 32),
            Semantics(
              header: true,
              child: Text(l10n.yourMistakes, style: textTheme.titleLarge),
            ),
            const SizedBox(height: 12),
            for (final mistake in mistakes) _MistakeCard(mistake, l10n: l10n),
          ],
        ],
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  final Mistake mistake;
  final AppStrings l10n;

  const _MistakeCard(this.mistake, {required this.l10n});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (question, answer) = mistake;
    final prompt = question.prompt;

    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A picture can shrink, a name must stay readable.
            prompt is NamePrompt ? prompt : SizedBox(height: 96, child: prompt),
            const SizedBox(height: 12),
            _answer(
              Icons.cancel,
              colorScheme.error,
              '${l10n.yourAnswer} ${question.labels[answer]}',
            ),
            const SizedBox(height: 8),
            _answer(
              Icons.check_circle,
              colorScheme.success,
              '${l10n.correctAnswer} ${question.labels[question.correctIndex]}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _answer(IconData icon, Color color, String text) => Row(
    children: [
      Icon(icon, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}
