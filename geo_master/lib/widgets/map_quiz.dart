import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';

// Guessed and missed differ in lightness and on the blue-yellow axis, so
// color-blind players can tell them apart, on light and dark backgrounds.
const guessedColor = Color(0xFF22C55E);
const missedColor = Color(0xFFB020BF);
// Only used with a cross and a text, next to guessedColor.
const wrongColor = Color(0xFFB91C1C);
const smallCountryColor = Color(0xFFF59E0B);

extension SvgHex on Color {
  String get svgHex => '#${toARGB32().toRadixString(16).substring(2)}';
}

class MapLegend extends StatelessWidget {
  final Color color;
  final String label;

  const MapLegend(this.color, this.label, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

Future<bool> confirmGiveUp(BuildContext context, AppStrings l10n) => _confirm(
  context,
  l10n,
  title: l10n.giveUpQuestion,
  warning: l10n.giveUpWarning,
  action: l10n.giveUp,
);

Future<bool> confirmLeave(BuildContext context, AppStrings l10n) => _confirm(
  context,
  l10n,
  title: l10n.leaveQuestion,
  warning: l10n.leaveWarning,
  action: l10n.leave,
);

Future<bool> _confirm(
  BuildContext context,
  AppStrings l10n, {
  required String title,
  required String warning,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(warning),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              action,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepPlaying),
          ),
        ],
      ),
    ) ??
    false;
