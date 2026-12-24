import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vent_entry.dart';
import '../state/thought_dump_controller.dart';
import '../theme/emotion_palette.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/reflection_card.dart';
import 'pin_lock_dialog.dart';

/// Full entry transcript, emotion score breakdown, calming reflection,
/// and instant lock/unlock + delete controls.
class EntryDetailScreen extends StatelessWidget {
  const EntryDetailScreen({
    super.key,
    required this.controller,
    required this.entryId,
  });

  final ThoughtDumpController controller;
  final String entryId;

  static final DateFormat _fullDate = DateFormat('EEEE, MMM d, y · h:mm a');

  Future<void> _toggleLock(BuildContext context, VentEntry entry) async {
    if (entry.isLocked && controller.hasPin) {
      final ok = await PinLockDialog.ensureUnlocked(
        context,
        controller: controller,
        title: 'Unlock entry',
        subtitle: 'Enter your PIN to remove the lock on this thought.',
      );
      if (!ok || !context.mounted) return;
    }
    await controller.toggleLock(entry.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final match = controller.entries.where((e) => e.id == entryId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Entry')),
            body: const Center(child: Text('This entry was deleted.')),
          );
        }

        final entry = match.first;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final brightness = theme.brightness;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Entry'),
            actions: [
              IconButton(
                tooltip: entry.isLocked ? 'Unlock entry' : 'Lock entry',
                onPressed: () => _toggleLock(context, entry),
                icon: Icon(
                  entry.isLocked
                      ? Icons.lock_rounded
                      : Icons.lock_open_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Delete entry',
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  await controller.deleteEntry(entry.id);
                  if (navigator.canPop()) navigator.pop();
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: const Text('Entry deleted from this device.'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () => controller.undoDelete(),
                        ),
                      ),
                    );
                },
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        EmotionChip(emotion: entry.dominantEmotion),
                        if (entry.isLocked)
                          Chip(
                            avatar: Icon(
                              Icons.lock_rounded,
                              size: 16,
                              color: scheme.secondary,
                            ),
                            label: const Text('Locked'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _fullDate.format(entry.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (entry.durationMs > 0 || entry.wordCount > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (entry.durationMs > 0)
                            'Duration ${entry.formattedDuration}',
                          '${entry.wordCount} ${entry.wordCount == 1 ? 'word' : 'words'}',
                        ].join('  ·  '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'What you shared',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SelectableText(
                              entry.transcript,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ReflectionCard(
                      emotion: entry.dominantEmotion,
                      text: entry.reflection,
                    ),
                    const SizedBox(height: 20),
                    _EmotionBreakdownCard(entry: entry, brightness: brightness),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _toggleLock(context, entry),
                          icon: Icon(
                            entry.isLocked
                                ? Icons.lock_open_rounded
                                : Icons.lock_outline_rounded,
                          ),
                          label: Text(
                            entry.isLocked ? 'Unlock entry' : 'Lock entry',
                          ),
                        ),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            foregroundColor: scheme.error,
                          ),
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final navigator = Navigator.of(context);
                            await controller.deleteEntry(entry.id);
                            if (navigator.canPop()) navigator.pop();
                            messenger
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Entry deleted from this device.',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () => controller.undoDelete(),
                                  ),
                                ),
                              );
                          },
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete instantly'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmotionBreakdownCard extends StatelessWidget {
  const _EmotionBreakdownCard({
    required this.entry,
    required this.brightness,
  });

  final VentEntry entry;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scores = entry.sortedScores;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emotion breakdown',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              entry.dominantEmotion.supportiveSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ...scores.map((item) {
              final pct = (item.value * 100).round();
              final fg = EmotionPalette.foregroundFor(item.key, brightness);
              final bg = EmotionPalette.backgroundFor(item.key, brightness);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          EmotionPalette.iconFor(item.key),
                          size: 16,
                          color: fg,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.key.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: item.value.clamp(0.0, 1.0),
                        minHeight: 8,
                        color: fg,
                        backgroundColor: bg,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
