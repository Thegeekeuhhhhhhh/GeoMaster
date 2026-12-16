import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/widgets/status_colors.dart';

/// The grid of answers of a multiple-choice quiz, with the result underneath.
class AnswerChoices extends StatelessWidget {
  final List<String> labels;
  final int correctIndex;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final AppStrings l10n;

  const AnswerChoices({
    super.key,
    required this.labels,
    required this.correctIndex,
    required this.selectedIndex,
    required this.onSelected,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final answered = selectedIndex != null;
    final isRight = selectedIndex == correctIndex;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < labels.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _choice(i, colorScheme)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < labels.length
                        ? _choice(i + 1, colorScheme)
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ),
        // Always in the tree, so that screen readers announce the change.
        Semantics(
          liveRegion: true,
          child: Text(
            !answered
                ? ''
                : isRight
                ? l10n.correct
                : '${l10n.incorrect} ${labels[correctIndex]}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isRight ? colorScheme.success : colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }

  Widget _choice(int index, ColorScheme colorScheme) {
    final answered = selectedIndex != null;
    final isCorrect = answered && index == correctIndex;
    final isWrong = answered && !isCorrect && index == selectedIndex;
    final color = isCorrect
        ? colorScheme.success
        : isWrong
        ? colorScheme.error
        : colorScheme.onSurface;

    return OutlinedButton(
      onPressed: answered ? null : () => onSelected(index),
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 60)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        foregroundColor: WidgetStatePropertyAll(color),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: colorScheme.primary, width: 3)
              : BorderSide(
                  color: isCorrect || isWrong ? color : colorScheme.outline,
                  width: 2,
                ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              labels[index],
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          // Not by color alone: the icon also tells right from wrong.
          if (isCorrect) const Icon(Icons.check_circle),
          if (isWrong) const Icon(Icons.cancel),
        ],
      ),
    );
  }
}
