import 'package:flutter/material.dart';
import 'package:geo_master/models/game.dart';

import 'game_icon.dart';

class TopicCard extends StatelessWidget {
  final Game game;

  /// False on phones, where the description is only shown once it is opened.
  final bool showDescription;
  final VoidCallback onTap;

  const TopicCard({
    super.key,
    required this.game,
    required this.showDescription,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          focusColor: colorScheme.primary.withValues(alpha: 0.25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: game.color.withValues(alpha: 0.18),
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: GameIcon(game.icon, height: 64),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Text(
                      game.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (showDescription) ...[
                      const SizedBox(height: 6),
                      Text(
                        game.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The [games] in rows of 3 cards, or 2 on a phone.
class GameGrid extends StatelessWidget {
  final List<Game> games;
  final ValueChanged<Game> onOpen;

  const GameGrid({super.key, required this.games, required this.onOpen});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 14.0;
      final wide = constraints.maxWidth >= 600;
      final columns = wide
          ? 3
          // Very large text needs the whole width.
          : MediaQuery.textScalerOf(context).scale(1) > 1.5
          ? 1
          : 2;
      return Column(
        children: [
          for (var start = 0; start < games.length; start += columns)
            Padding(
              padding: const EdgeInsets.only(bottom: gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i < games.length
                            ? TopicCard(
                                game: games[i],
                                showDescription: wide,
                                onTap: () => onOpen(games[i]),
                              )
                            : const SizedBox(),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
