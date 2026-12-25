import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';
import '../state/thought_dump_controller.dart';
import '../theme/emotion_palette.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/empty_state.dart';

/// Calm emotion distribution summary, gentle stats, and reflection prompts.
/// Designed with zero guilt-tripping streaks or productivity scores.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.controller,
    this.onRequestVentTab,
  });

  final ThoughtDumpController controller;
  final VoidCallback? onRequestVentTab;

  String _formatTotalDuration(int ms) {
    final totalSeconds = (ms / 1000).round();
    if (totalSeconds < 60) return '${totalSeconds}s';
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes < 60) return '${minutes}m ${seconds}s';
    final hours = minutes ~/ 60;
    final remMinutes = minutes % 60;
    return '${hours}h ${remMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final entries = controller.entries;
        final counts = controller.emotionCounts;
        final topEmotion = controller.mostFrequentEmotion;

        final sortedCounts = counts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final total = entries.length;
        final totalWords =
            entries.fold<int>(0, (sum, entry) => sum + entry.wordCount);

        return Scaffold(
          appBar: AppBar(title: const Text('Insights')),
          body: SafeArea(
            child: entries.isEmpty
                ? EmptyState(
                    icon: Icons.auto_graph_rounded,
                    title: 'Gentle patterns live here',
                    subtitle:
                        'Gentle patterns from your venting space will appear here.',
                    action: onRequestVentTab == null
                        ? null
                        : FilledButton.icon(
                            onPressed: onRequestVentTab,
                            icon: const Icon(Icons.mic_rounded),
                            label: const Text('Record your first vent'),
                          ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                        children: [
                          Text(
                            'Your emotional weather',
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'No streaks, no scores — just a quiet mirror of what you have carried.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'Entries',
                                  value: '$total',
                                  icon: Icons.forum_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: 'Locked',
                                  value: '${controller.lockedCount}',
                                  icon: Icons.lock_outline_rounded,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: controller.totalDurationMs > 0
                                      ? 'Spoken'
                                      : 'Words',
                                  value: controller.totalDurationMs > 0
                                      ? _formatTotalDuration(
                                          controller.totalDurationMs,
                                        )
                                      : '$totalWords',
                                  icon: controller.totalDurationMs > 0
                                      ? Icons.schedule_rounded
                                      : Icons.notes_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (topEmotion != null)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Most frequent feeling',
                                      style:
                                          theme.textTheme.labelLarge?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    EmotionChip(emotion: topEmotion),
                                    const SizedBox(height: 12),
                                    Text(
                                      controller.reflections
                                          .promptFor(topEmotion),
                                      style:
                                          theme.textTheme.bodyLarge?.copyWith(
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Distribution',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 14),
                                  ...sortedCounts.map((item) {
                                    final EmotionType emotion = item.key;
                                    final ratio =
                                        total == 0 ? 0.0 : item.value / total;
                                    final pct = (ratio * 100).round();
                                    final fg = EmotionPalette.foregroundFor(
                                      emotion,
                                      brightness,
                                    );
                                    final bg = EmotionPalette.backgroundFor(
                                      emotion,
                                      brightness,
                                    );
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                EmotionPalette.iconFor(emotion),
                                                size: 16,
                                                color: fg,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  emotion.label,
                                                  style: theme
                                                      .textTheme.bodyMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${item.value} ($pct%)',
                                                style: theme
                                                    .textTheme.labelMedium
                                                    ?.copyWith(
                                                  color: fg,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: LinearProgressIndicator(
                                              value: ratio,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
