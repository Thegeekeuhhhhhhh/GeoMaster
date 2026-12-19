import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/services/settings_service.dart';

/// 3:07, or 1:03:07 from one hour.
String formatTime(Duration time) {
  String pad(int part) => part.toString().padLeft(2, '0');
  final minutes = time.inMinutes.remainder(60);
  final seconds = pad(time.inSeconds.remainder(60));
  return time.inHours > 0
      ? '${time.inHours}:${pad(minutes)}:$seconds'
      : '$minutes:$seconds';
}

/// The time of the [stopwatch], which the quiz starts and stops, with a button
/// to hide it. Only this widget is rebuilt every second, not the quiz.
class QuizTimer extends StatefulWidget {
  final Stopwatch stopwatch;
  final AppStrings l10n;

  const QuizTimer({super.key, required this.stopwatch, required this.l10n});

  @override
  State<QuizTimer> createState() => _QuizTimerState();
}

class _QuizTimerState extends State<QuizTimer> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _waitForNextSecond();
  }

  void _waitForNextSecond() {
    final passed = widget.stopwatch.elapsed.inMilliseconds % 1000;
    _timer = Timer(
      Duration(milliseconds: 1000 - passed),
      () => setState(_waitForNextSecond),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final l10n = widget.l10n;
    final shown = SettingsService.showTimer;
    final time = formatTime(widget.stopwatch.elapsed);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The press must not take the focus away from the answer.
        TextFieldTapRegion(
          child: IconButton(
            onPressed: () {
              SettingsService.setShowTimer(!shown);
              setState(() {});
            },
            tooltip: shown ? l10n.hideTimer : l10n.showTimer,
            icon: Icon(shown ? Icons.timer_outlined : Icons.timer_off_outlined),
            iconSize: 20,
            color: color,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ),
        if (shown)
          // Apart from the button and the score, and not a live region: screen
          // readers must only read the time when the player goes to it.
          Semantics(
            container: true,
            child: Text(
              time,
              semanticsLabel: '${l10n.time}: $time',
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}
