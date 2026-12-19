import 'package:flutter/material.dart';
import 'game_icon.dart';

class TopicCard extends StatelessWidget {
  final String icon;
  final String label;
  final String description;
  final Color accentColor;
  final bool comingSoon;
  final String comingSoonLabel;
  final VoidCallback onTap;
  final String optionsLabel;

  /// Opens other ways to play, from a button on the card.
  final VoidCallback? onOptions;

  const TopicCard({
    super.key,
    required this.icon,
    required this.label,
    required this.description,
    required this.accentColor,
    required this.onTap,
    this.comingSoon = false,
    this.comingSoonLabel = '',
    this.optionsLabel = '',
    this.onOptions,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final card = Semantics(
      button: true,
      enabled: !comingSoon,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: accentColor, width: 5)),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: comingSoon ? null : onTap,
            focusColor: colorScheme.primary.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  GameIcon(icon, height: 44),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: comingSoon
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurface,
                              ),
                            ),
                            if (comingSoon) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  comingSoonLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onOptions != null)
                    const SizedBox(width: 40)
                  else if (!comingSoon)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (onOptions == null) return card;

    return Stack(
      alignment: Alignment.centerRight,
      children: [
        card,
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: optionsLabel,
            icon: const Icon(Icons.tune),
            onPressed: onOptions,
          ),
        ),
      ],
    );
  }
}
