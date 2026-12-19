import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/widgets/game_icon.dart';

class LoadError extends StatelessWidget {
  final AppStrings l10n;
  final VoidCallback onRetry;

  const LoadError({super.key, required this.l10n, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GameIcon('warning', height: 56),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.genericError,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    ),
  );
}
