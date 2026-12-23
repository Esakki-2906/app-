import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';
import '../theme/emotion_palette.dart';

/// Styled pill badge displaying a detected or filterable [EmotionType].
class EmotionChip extends StatelessWidget {
  const EmotionChip({
    super.key,
    required this.emotion,
    this.percentage,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });

  final EmotionType emotion;
  final int? percentage;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final fg = EmotionPalette.foregroundFor(emotion, brightness);
    final bg = EmotionPalette.backgroundFor(emotion, brightness);
    final scheme = Theme.of(context).colorScheme;
    final text = percentage == null ? emotion.label : '${emotion.label} $percentage%';

    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: selected ? fg : bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? fg : fg.withValues(alpha: 0.25),
          width: selected ? 1.2 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            EmotionPalette.iconFor(emotion),
            size: compact ? 14 : 16,
            color: selected ? scheme.surface : fg,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w600,
              color: selected ? scheme.surface : fg,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return chip;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: chip,
      ),
    );
  }
}
