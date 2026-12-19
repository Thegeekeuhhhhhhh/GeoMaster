import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

/// Must stay true: update it when the app stores something new.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppStrings.current;
    final sections = {
      l10n.privacyAccountTitle: l10n.privacyAccount,
      l10n.privacyScoresTitle: l10n.privacyScores,
      l10n.privacyLeaderboardTitle: l10n.privacyLeaderboard,
      l10n.privacyDeviceTitle: l10n.privacyDevice,
      l10n.privacyServicesTitle: l10n.privacyServices,
      l10n.privacyDeleteTitle: l10n.privacyDelete,
    };

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        title: Text(
          l10n.privacy,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: BackButton(color: colorScheme.primary),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            for (final MapEntry(key: title, value: text)
                in sections.entries) ...[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}
