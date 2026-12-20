import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// The message that came with a gift link, shown over the globe like a card.
class GiftMessage extends StatelessWidget {
  const GiftMessage({super.key, required this.message, required this.onClose});

  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: 'Message for you',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.warmCream.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x55000000), blurRadius: 18),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 6, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A MESSAGE FOR YOU',
                        style: text.labelSmall?.copyWith(
                          color: Palette.mutedRed,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: text.bodyLarge?.copyWith(
                          color: Palette.deepNight,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onClose,
                tooltip: 'Close message',
                color: Palette.deepNight,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
