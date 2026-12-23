import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';
import '../theme/emotion_palette.dart';

/// Soft calming reflection card shown below a transcript preview or entry detail.
class ReflectionCard extends StatelessWidget {
  const ReflectionCard({
    super.key,
    required this.text,
    this.emotion = EmotionType.neutral,
    this.title = 'Calming reflection',
  });

  final String text;
  final EmotionType emotion;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final fg = EmotionPalette.foregroundFor(emotion, brightness);
    final bg = EmotionPalette.backgroundFor(emotion, brightness);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: brightness == Brightness.dark ? 0.65 : 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_rounded, size: 18, color: fg),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
