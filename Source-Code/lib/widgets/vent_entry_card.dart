import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vent_entry.dart';
import 'emotion_chip.dart';

/// Vault list item card supporting locked redaction and instant lock/delete actions.
class VentEntryCard extends StatelessWidget {
  const VentEntryCard({
    super.key,
    required this.entry,
    required this.isUnlocked,
    required this.onTap,
    required this.onToggleLock,
    required this.onDelete,
  });

  final VentEntry entry;
  final bool isUnlocked;
  final VoidCallback onTap;
  final VoidCallback onToggleLock;
  final VoidCallback onDelete;

  static final DateFormat _dateFormat = DateFormat('MMM d, h:mm a');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final redacted = entry.isLocked && !isUnlocked;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EmotionChip(
                    emotion: entry.dominantEmotion,
                    compact: true,
                  ),
                  if (entry.isLocked) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            redacted
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            size: 13,
                            color: scheme.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            redacted ? 'Locked' : 'Unlocked',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    tooltip: entry.isLocked ? 'Unlock entry' : 'Lock entry',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleLock,
                    icon: Icon(
                      entry.isLocked
                          ? Icons.lock_outline_rounded
                          : Icons.lock_open_rounded,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete entry',
                    visualDensity: VisualDensity.compact,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: scheme.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: redacted
                    ? Row(
                        children: [
                          Icon(
                            Icons.visibility_off_outlined,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Locked entry — tap to view or unlock.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Text(
                        entry.previewText,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _dateFormat.format(entry.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (entry.durationMs > 0) ...[
                      Text(
                        '  ·  ${entry.formattedDuration}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (!redacted) ...[
                      Text(
                        '  ·  ${entry.wordCount} ${entry.wordCount == 1 ? 'word' : 'words'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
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
