import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../pages/auth_page.dart';
import '../services/auth_service.dart';
import '../services/score_service.dart';
import 'game_icon.dart';
import 'quiz_timer.dart';
import 'status_colors.dart';

/// Closes the quiz, unless the player already left it while the score was saving.
void _closeQuiz(BuildContext context) {
  if (ModalRoute.of(context)?.isCurrent ?? false) {
    Navigator.pop(context);
  }
}

/// Saves the scores kept on the device. If that fails, a message with a retry
/// button stays on screen, whatever the page, without blocking the player.
Future<void> savePendingScores(ScaffoldMessengerState messenger) async {
  final saved = await ScoreService.sendPendingScores();
  if (!messenger.mounted) return;
  messenger.clearMaterialBanners();
  if (saved) return;

  final l10n = AppStrings.current;
  messenger.showMaterialBanner(
    MaterialBanner(
      content: Text(l10n.scoreNotSaved),
      actions: [
        TextButton(
          // Signed out when the session expired: the score waits for its player.
          onPressed: () {
            if (AuthService.isLoggedIn) savePendingScores(messenger);
          },
          child: Text(l10n.retry),
        ),
        TextButton(
          onPressed: messenger.clearMaterialBanners,
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}

/// Shows the result and saves the score, unless it was a [practice] game. Once
/// it is saved, or the player chose not to, calls [onDone], which by default
/// closes the quiz page: callers must not pop it again.
///
/// Completes once all of this is over, sign-in included.
Future<void> saveScoreWithAuthGate({
  required BuildContext context,
  required String quizType,
  required int score,
  required int total,
  required Duration time,
  bool practice = false,
  void Function(BuildContext context) onDone = _closeQuiz,
}) async {
  if (!context.mounted) {
    return;
  }

  final cs = Theme.of(context).colorScheme;
  final ratio = score / total;
  final l10n = AppStrings.current;
  final result = '${l10n.scored} $score ${l10n.outOf} $total';

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: cs.surface,
      title: Text(
        score == total ? l10n.perfectScore : l10n.doneTitle,
        style: TextStyle(fontWeight: FontWeight.bold, color: cs.onSurface),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (score == total) ...[
            const GameIcon('trophy', height: 72),
            const SizedBox(height: 16),
          ],
          Text(result, style: TextStyle(fontSize: 16, color: cs.onSurface)),
          const SizedBox(height: 4),
          Text(
            '${l10n.time}: ${formatTime(time)}',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: cs.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(cs.forScore(ratio)),
          ),
          if (practice) ...[
            const SizedBox(height: 16),
            Text(l10n.practiceGame),
          ],
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.pop(dialogContext);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: cs.primary,
            foregroundColor: cs.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(l10n.continueButton),
        ),
      ],
    ),
  );

  if (!context.mounted) {
    return;
  }

  if (practice) {
    onDone(context);
    return;
  }

  // Taken now: the player can leave the quiz while the score is saving.
  final messenger = ScaffoldMessenger.of(context);

  Future<String> keepScore() => ScoreService.keepScore(
    quizType: quizType,
    score: score,
    total: total,
    time: time,
  );

  Future<void> sendAndFinish() async {
    await savePendingScores(messenger);
    if (context.mounted) onDone(context);
  }

  // Already logged in so it saves immediately and go back
  if (AuthService.isLoggedIn) {
    await keepScore();
    await sendAndFinish();
    return;
  }

  // Not logged in so it shows bottom sheet with login option
  final signsIn = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final scs = Theme.of(sheetContext).colorScheme;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scs.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.saveScoreTitle,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: scs.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$result\n${l10n.signInSubtitle}',
              textAlign: TextAlign.center,
              style: TextStyle(color: scs.onSurfaceVariant, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: scs.primary,
                  foregroundColor: scs.onPrimary,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '${l10n.signIn} / ${l10n.signUp}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext, false),
              child: Text(
                l10n.skipForNow,
                style: TextStyle(color: scs.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );

  // Null if the player closed the sheet, to stay on the quiz.
  if (signsIn == null || !context.mounted) return;
  if (!signsIn) {
    onDone(context);
    return;
  }

  // Google, GitHub and Discord leave the app to sign in.
  final scoreId = await keepScore();
  if (!context.mounted) return;

  final didLogin = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const AuthPage(isModal: false)),
  );

  if (didLogin == true && AuthService.isLoggedIn) {
    await sendAndFinish();
  } else {
    await ScoreService.dropPendingScore(scoreId);
  }
}
